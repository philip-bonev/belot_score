// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import 'package:belot_score/game.dart';
import 'package:belot_score/game_session.dart';
import 'package:belot_score/gamesbloc.dart';
import 'package:belot_score/score.dart';
import 'package:belot_score/settings_bloc.dart';
import 'package:belot_score/main.dart' show MyApp;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Box<GameSession> box;
  late Box settingsBox;
  var boxCounter = 0;

  setUpAll(() async {
    // Use a temporary directory so tests never touch real app storage.
    tempDir = Directory.systemTemp.createTempSync('belot_score_test');
    Hive.init(tempDir.path);
    Hive.registerAdapter(ScoreAdapter());
    Hive.registerAdapter(GameAdapter());
    Hive.registerAdapter(GameSessionAdapter());
  });

  setUp(() async {
    // A fresh box per test. Hive futures created inside a widget test's
    // fake-async zone stall once that test ends, so tests must never share a
    // box (or chain Hive operations across tests).
    box = await Hive.openBox<GameSession>('sessions_${boxCounter++}');
    settingsBox = await Hive.openBox('settings_${boxCounter++}');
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
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
              create: (context) => GamesBloc(sessionBox: box)),
          ChangeNotifierProvider(
              create: (context) => SettingsBloc(settingsBox: settingsBox)),
        ],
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

  /// Starts a session from the welcome screen.
  Future<void> startSession(WidgetTester tester) async {
    await tester.tap(find.text('Start a session'));
    await flushHiveIo(tester);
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

  testWidgets('shows the welcome screen when there is no session',
      (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.text('No sessions yet'), findsOneWidget);
    expect(find.text('Start a session'), findsOneWidget);
    // No score rows and no game actions without a game in progress; the FAB
    // menu still offers the settings.
    expect(find.byType(ListTile), findsNothing);
    expect(find.byTooltip('Add'), findsNothing);
    expect(find.byTooltip('Settings'), findsOneWidget);
  });

  testWidgets('starts a session and adds a score entry',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await startSession(tester);

    // The game in progress starts at 0 - 0.
    expect(find.text('0'), findsNWidgets(2));

    await addScore(tester, '13', '60');

    // The row shows the entry and the overall score is updated.
    expect(find.text('13 - 60'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
  });

  testWidgets('asks whether the game is finished at 151 and can continue',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await startSession(tester);
    await addScore(tester, '151', '0');

    // Reaching 151 asks, and "No" keeps the game going.
    expect(find.text('Game finished?'), findsOneWidget);
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();

    expect(find.text('151 - 0'), findsOneWidget);
    expect(find.text('151'), findsOneWidget);
  });

  testWidgets('finishing a game shows the session summary and can start a new one',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await startSession(tester);
    await addScore(tester, '151', '0');

    await tester.tap(find.text('Yes'));
    await flushHiveIo(tester);

    // The finished game stays in the session history.
    expect(find.text('Session summary'), findsOneWidget);
    expect(find.text('Games: 1'), findsOneWidget);
    expect(find.text('Games won: 1 : 0'), findsOneWidget);
    expect(find.text('Total points: 151 : 0'), findsOneWidget);

    // The next game only starts when the user asks for it.
    await tester.tap(find.text('Start new game'));
    await flushHiveIo(tester);
    expect(find.text('0'), findsNWidgets(2));
  });

  testWidgets('delete asks for confirmation and can be cancelled',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await startSession(tester);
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
    await startSession(tester);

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

  testWidgets('sessions list shows the history and a session can be deleted',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await startSession(tester);
    await addScore(tester, '20', '30');

    await tester.tap(find.byTooltip('Sessions'));
    await tester.pumpAndSettle();

    expect(find.text('Session 1'), findsOneWidget);
    expect(find.textContaining('Games: 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete session'));
    await tester.pumpAndSettle();
    expect(find.text('Delete session?'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await flushHiveIo(tester);

    expect(find.text('No sessions yet'), findsOneWidget);
  });

  testWidgets('starting a new session keeps the old one in the history',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await startSession(tester);
    await addScore(tester, '20', '30');

    // Open the FAB menu and start a new session from it.
    await tester.tap(find.byType(AnimatedIcon));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('New session'));
    await tester.pumpAndSettle();
    expect(find.text('Start a new session?'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await flushHiveIo(tester);

    // The new session is being played now.
    expect(find.text('0'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Sessions'));
    await tester.pumpAndSettle();
    expect(find.text('Session 1'), findsOneWidget);
    expect(find.text('Session 2'), findsOneWidget);
  });

  testWidgets('settings screen offers theme and language choices',
      (WidgetTester tester) async {
    await pumpApp(tester);

    // The settings button lives in the FAB menu, also before a session exists.
    await tester.tap(find.byType(AnimatedIcon));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Auto'), findsNWidgets(2));
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Български'), findsOneWidget);
  });

  testWidgets('theme and language choices are applied',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(AnimatedIcon));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await flushHiveIo(tester);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark);

    await tester.tap(find.text('Български'));
    await flushHiveIo(tester);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.locale, const Locale('bg'));
    // The new language is visible right away.
    expect(find.text('Настройки'), findsOneWidget);
    expect(find.text('Тема'), findsOneWidget);
    expect(find.text('Тъмна'), findsOneWidget);
  });
}
