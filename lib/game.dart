// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:hive/hive.dart';
import 'package:belot_score/score.dart';

part 'game.g.dart';

/// One played game: a list of score entries plus the moment the game was
/// finished (null while it is still being played).
///
/// The object is mutable and lives inside a Hive box, so every change must be
/// written back with `box.put(...)` on the owning session to be persisted.
@HiveType(typeId: 3)
class Game {
  Game({required this.startedAt, this.finishedAt, List<Score>? entries})
      : entries = entries ?? <Score>[];

  @HiveField(1)
  final DateTime startedAt;

  @HiveField(2)
  DateTime? finishedAt;

  @HiveField(3)
  final List<Score> entries;

  bool get isFinished => finishedAt != null;

  /// Running total of all entries of this game.
  Score get total {
    int totalLeft = 0;
    int totalRight = 0;
    for (var scoreEntry in entries) {
      totalLeft += scoreEntry.left;
      totalRight += scoreEntry.right;
    }
    return Score(left: totalLeft, right: totalRight);
  }

  @override
  String toString() {
    return 'Game(${total.toString()}, finished: $isFinished)';
  }
}
