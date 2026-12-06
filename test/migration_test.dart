// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:belot_score/game.dart';
import 'package:belot_score/game_session.dart';
import 'package:belot_score/gamesbloc.dart';
import 'package:belot_score/score.dart';

void main() {
  late Directory tempDir;
  var boxCounter = 0;

  setUpAll(() async {
    tempDir = Directory.systemTemp.createTempSync('belot_score_migration_test');
    Hive.init(tempDir.path);
    Hive.registerAdapter(ScoreAdapter());
    Hive.registerAdapter(GameAdapter());
    Hive.registerAdapter(GameSessionAdapter());
  });

  tearDownAll(() async {
    await Hive.close();
    try {
      tempDir.deleteSync(recursive: true);
    } on FileSystemException {
      // Open box files can linger on some platforms; the OS temp dir is
      // cleaned up regularly anyway.
    }
  });

  test('legacy scores move into session 1, game 1', () async {
    final legacyBox = await Hive.openBox<Score>('legacy_scores_${boxCounter++}');
    final sessionBox =
        await Hive.openBox<GameSession>('sessions_${boxCounter++}');
    await legacyBox.add(Score(left: 12, right: 34));
    await legacyBox.add(Score(left: 5, right: 6));

    await migrateLegacyScores(legacyBox, sessionBox);

    expect(legacyBox.isEmpty, isTrue);
    expect(sessionBox.length, 1);
    final migrated = sessionBox.values.first;
    expect(migrated.id, 1);
    expect(migrated.games.length, 1);
    expect(migrated.games.single.entries,
        [Score(left: 12, right: 34), Score(left: 5, right: 6)]);
  });

  test('migration keeps existing sessions untouched', () async {
    final legacyBox = await Hive.openBox<Score>('legacy_scores_${boxCounter++}');
    final sessionBox =
        await Hive.openBox<GameSession>('sessions_${boxCounter++}');
    await legacyBox.add(Score(left: 1, right: 2));
    final existing = GameSession(id: 7, createdAt: DateTime(2026, 1, 1));
    await sessionBox.put(existing.id, existing);

    await migrateLegacyScores(legacyBox, sessionBox);

    // Nothing is migrated over existing sessions and no data is dropped.
    expect(legacyBox.length, 1);
    expect(sessionBox.length, 1);
    expect(sessionBox.values.first.id, 7);
  });

  test('migration does nothing without legacy scores', () async {
    final legacyBox = await Hive.openBox<Score>('legacy_scores_${boxCounter++}');
    final sessionBox =
        await Hive.openBox<GameSession>('sessions_${boxCounter++}');

    await migrateLegacyScores(legacyBox, sessionBox);

    expect(sessionBox.isEmpty, isTrue);
  });
}
