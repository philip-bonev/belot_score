// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:hive/hive.dart';
import 'package:belot_score/game.dart';
import 'package:belot_score/score.dart';

part 'game_session.g.dart';

/// A session is what the players sit down to play: one or more [Game]s played
/// one after another. Sessions are identified by their sequential [id] and the
/// [createdAt] date and time, and may carry a user given [name].
///
/// The object is mutable and lives inside a Hive box, so every change must be
/// written back with `box.put(...)` to be persisted.
@HiveType(typeId: 2)
class GameSession {
  GameSession({
    required this.id,
    required this.createdAt,
    this.name,
    List<Game>? games,
  }) : games = games ?? <Game>[];

  /// Sequential session number shown to the user.
  @HiveField(1)
  final int id;

  /// When the session was started; part of its default identity.
  @HiveField(2)
  final DateTime createdAt;

  /// Optional user given name; when null the default label is used.
  @HiveField(3)
  String? name;

  /// Games of this session in the order they were played.
  @HiveField(4)
  final List<Game> games;

  /// The game being played now, null when the last game is already finished.
  Game? get currentGame {
    if (games.isEmpty) {
      return null;
    }
    final lastGame = games.last;
    return lastGame.isFinished ? null : lastGame;
  }

  /// Sum of the points of every game of this session.
  Score get totalPoints {
    int totalLeft = 0;
    int totalRight = 0;
    for (var game in games) {
      final gameTotal = game.total;
      totalLeft += gameTotal.left;
      totalRight += gameTotal.right;
    }
    return Score(left: totalLeft, right: totalRight);
  }

  /// Games won by the left side (higher total when the game was finished).
  int get gamesWonLeft => games
      .where((game) => game.isFinished && game.total.left > game.total.right)
      .length;

  /// Games won by the right side (higher total when the game was finished).
  int get gamesWonRight => games
      .where((game) => game.isFinished && game.total.right > game.total.left)
      .length;

  @override
  String toString() {
    return 'GameSession($id, ${createdAt.toIso8601String()}, games: ${games.length})';
  }
}
