// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import 'package:belot_score/score.dart';
import 'package:belot_score/gamesbloc.dart';
import 'package:belot_score/main.dart' show MyApp;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Box<Score> box;
  var boxCounter = 0;

  setUpAll(() async {
    // Use a temporary directory so tests never touch real app storage.
    tempDir = Directory.systemTemp.createTempSync('belot_score_test');
    Hive.init(tempDir.path);
    Hive.registerAdapter(ScoreAdapter());
  });

  setUp(() async {
    // A fresh box per test. Hive futures created inside a widget test's
    // fake-async zone stall once that test ends, so tests must never share a
    // box (or chain Hive operations across tests).
    box = await Hive.openBox<Score>('scores_${boxCounter++}');
  });

  tearDownAll(() async {
    // Best effort: closing boxes can stall on the reason described above, so
    // never let it hang the test run (a stalled future does not keep the VM
    // alive, the test process still exits).
    try {
      await Hive.close().timeout(const Duration(seconds: 5));
    } on TimeoutException {
      // Ignore: the leftover box files live in the temp dir anyway.
    }
    try {
      tempDir.deleteSync(recursive: true);
    } on FileSystemException {
      // Open box files can linger on some platforms; the OS temp dir is
      // cleaned up regularly anyway.
    }
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => GamesBloc(scoreBox: box),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Hive performs real file I/O, which does not complete while a widget test
  /// is running in its fake-async zone. This gives the pending read/write a
  /// moment of real time so the save/delete future can finish and the loading
  /// spinner to go away.
  Future<void> flushHiveIo(WidgetTester tester) async {
    // Interleave short bursts of real time (for the I/O) with fake pumps
    // (for the awaiting code's continuations) until the operation settles.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 700));
  }

  Future<void> addScore(WidgetTester tester, String left, String right) async {
    // Open the FAB menu and tap "Add".
    await tester.tap(find.byType(AnimatedIcon));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();

    // Fill in the two fields and confirm.
    await tester.enterText(find.byType(TextFormField).at(0), left);
    await tester.enterText(find.byType(TextFormField).at(1), right);
    await tester.tap(find.text('OK'));
    await flushHiveIo(tester);
  }

  testWidgets('shows 0 - 0 when there are no scores',
      (WidgetTester tester) async {
    await pumpApp(tester);

    // The overall score in the app bar is empty.
    expect(find.text('0'), findsNWidgets(2));
    // No score rows yet.
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('adds a score entry from the dialog', (WidgetTester tester) async {
    await pumpApp(tester);
    await addScore(tester, '13', '60');

    // The row shows the entry and the overall score is updated.
    expect(find.text('13 - 60'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
  });

  testWidgets('delete asks for confirmation and can be cancelled',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await addScore(tester, '5', '10');

    // Deleting asks first...
    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();
    expect(find.text('Delete score?'), findsOneWidget);

    // ...and cancelling keeps the entry.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('5 - 10'), findsOneWidget);

    // Confirming removes it.
    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await flushHiveIo(tester);
    expect(find.text('5 - 10'), findsNothing);
  });

  testWidgets('input dialog validates empty values', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.byType(AnimatedIcon));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // The dialog stays open and shows a validation error.
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Points'), findsOneWidget);
  });
}
