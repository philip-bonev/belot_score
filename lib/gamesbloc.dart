// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:belot_score/game.dart';
import 'package:belot_score/game_session.dart';
import 'package:belot_score/score.dart';

/// Box holding the single game stored by versions up to 1.1.x. It is kept only
/// so those scores can be migrated into [sessionBoxName] on the first start
/// after an update.
const String scoreBoxName = 'scoreBox';

/// Box holding every [GameSession], keyed by its [GameSession.id].
const String sessionBoxName = 'sessionBox';

/// Points a side has to reach for the game to be nearly over; when it is
/// reached the user is asked whether the game is finished.
const int gameTargetScore = 151;

/// Moves the scores stored by older versions into session 1, game 1.
Future<void> migrateLegacyScores(
  Box<Score> legacyBox,
  Box<GameSession> sessionBox,
) async {
  if (sessionBox.isNotEmpty || legacyBox.isEmpty) {
    return;
  }
  final startedAt = DateTime.now();
  final migratedSession = GameSession(
    id: 1,
    createdAt: startedAt,
    games: [
      Game(
        startedAt: startedAt,
        entries: legacyBox.values.toList(),
      ),
    ],
  );
  await sessionBox.put(migratedSession.id, migratedSession);
  await legacyBox.clear();
}

class GamesBloc with ChangeNotifier {
  GamesBloc({Box<GameSession>? sessionBox}) {
    _sessionBox = sessionBox ?? Hive.box<GameSession>(sessionBoxName);
  }

  late Box<GameSession> _sessionBox;

  /// All sessions, oldest first.
  List<GameSession> get allSessions => List.unmodifiable(_sessionBox.values);

  /// The session being played now: the most recently created one.
  GameSession? get currentSession =>
      _sessionBox.isEmpty ? null : _sessionBox.values.last;

  /// The game being played now, null when the last game is already finished.
  Game? get currentGame => currentSession?.currentGame;

  /// Running total of the game being played now.
  Score get currentOverallScore =>
      currentGame?.total ?? Score(left: 0, right: 0);

  /// Score entries of the game being played now.
  List<Score> get allScores =>
      List.unmodifiable(currentGame?.entries ?? const <Score>[]);

  GameSession? sessionById(int id) => _sessionBox.get(id);

  /// True when [after] crosses [gameTargetScore] while [before] did not.
  bool _crossedTarget(Score before, Score after) {
    final beforeReached =
        before.left >= gameTargetScore || before.right >= gameTargetScore;
    final afterReached =
        after.left >= gameTargetScore || after.right >= gameTargetScore;
    return !beforeReached && afterReached;
  }

  int _nextSessionId() {
    int highestId = 0;
    for (var session in _sessionBox.values) {
      if (session.id > highestId) {
        highestId = session.id;
      }
    }
    return highestId + 1;
  }

  /// Returns the session with a game to add scores to, creating the session
  /// and its first game when there is nothing to play yet.
  GameSession _ensureActiveGame() {
    var session = currentSession;
    if (session == null) {
      session = GameSession(
        id: _nextSessionId(),
        createdAt: DateTime.now(),
        games: [Game(startedAt: DateTime.now())],
      );
    } else if (session.currentGame == null) {
      session.games.add(Game(startedAt: DateTime.now()));
    }
    return session;
  }

  /// Finishes the game being played; a game without scores leaves no trace in
  /// the history.
  void _closeActiveGame(GameSession session) {
    final game = session.currentGame;
    if (game == null) {
      return;
    }
    if (game.entries.isEmpty) {
      session.games.remove(game);
    } else {
      game.finishedAt = DateTime.now();
    }
  }

  /// Adds a score entry to the game being played and reports whether
  /// [gameTargetScore] was reached by it.
  Future<bool> addScoreEntry(Score newEntry) async {
    final session = _ensureActiveGame();
    final game = session.currentGame!;
    final before = game.total;
    game.entries.add(newEntry);
    await _sessionBox.put(session.id, session);
    notifyListeners();
    return _crossedTarget(before, game.total);
  }

  /// Updates a score entry of the game being played and reports whether
  /// [gameTargetScore] was reached by it.
  Future<bool> editScoreEntryAt(int indexInList, Score updatedEntry) async {
    final session = currentSession;
    final game = currentGame;
    if (session == null || game == null) {
      return false;
    }
    if (indexInList < 0 || indexInList >= game.entries.length) {
      return false;
    }
    final before = game.total;
    game.entries[indexInList] = updatedEntry;
    await _sessionBox.put(session.id, session);
    notifyListeners();
    return _crossedTarget(before, game.total);
  }

  Future<void> deleteScoreEntryAt(int indexInList) async {
    final session = currentSession;
    final game = currentGame;
    if (session == null || game == null) {
      return;
    }
    if (indexInList < 0 || indexInList >= game.entries.length) {
      return;
    }
    game.entries.removeAt(indexInList);
    await _sessionBox.put(session.id, session);
    notifyListeners();
  }

  /// Clears the scores of the game being played.
  Future<void> resetGame() async {
    final session = currentSession;
    final game = currentGame;
    if (session == null || game == null) {
      return;
    }
    game.entries.clear();
    await _sessionBox.put(session.id, session);
    notifyListeners();
  }

  /// Finishes the game being played and keeps it in the session history.
  Future<void> finishGame() async {
    final session = currentSession;
    if (session == null) {
      return;
    }
    _closeActiveGame(session);
    await _sessionBox.put(session.id, session);
    notifyListeners();
  }

  /// Starts the next game of the current session.
  Future<void> startNewGame() async {
    final session = currentSession;
    if (session == null) {
      await startNewSession();
      return;
    }
    if (session.currentGame != null) {
      return;
    }
    session.games.add(Game(startedAt: DateTime.now()));
    await _sessionBox.put(session.id, session);
    notifyListeners();
  }

  /// Finishes the current session and starts a fresh one with its first game.
  Future<void> startNewSession() async {
    final session = currentSession;
    if (session != null) {
      _closeActiveGame(session);
      await _sessionBox.put(session.id, session);
    }
    final newSession = GameSession(
      id: _nextSessionId(),
      createdAt: DateTime.now(),
      games: [Game(startedAt: DateTime.now())],
    );
    await _sessionBox.put(newSession.id, newSession);
    notifyListeners();
  }

  /// Sets a custom name on a session; null or an empty name clears it.
  Future<void> renameSession(int id, String? newName) async {
    final session = _sessionBox.get(id);
    if (session == null) {
      return;
    }
    final trimmedName = newName?.trim() ?? '';
    session.name = trimmedName.isEmpty ? null : trimmedName;
    await _sessionBox.put(id, session);
    notifyListeners();
  }

  Future<void> deleteSession(int id) async {
    await _sessionBox.delete(id);
    notifyListeners();
  }

  /// Deletes every session and score stored by the app.
  Future<void> resetAllData() async {
    await _sessionBox.clear();
    notifyListeners();
  }
}
