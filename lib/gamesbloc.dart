// Copyright 2026 Philip Bonev
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:belot_score/score.dart';

const String scoreBoxName = 'scoreBox';

class GamesBloc with ChangeNotifier {
  GamesBloc({Box<Score>? scoreBox}) {
    _scoreHistoryBox = scoreBox ?? Hive.box<Score>(scoreBoxName);
    _recalculateOverallScore();
  }

  late Box<Score> _scoreHistoryBox;
  Score _currentOverallScore = Score(left: 0, right: 0);

  Score get currentOverallScore => _currentOverallScore;
  List<Score> get allScores => List.unmodifiable(_scoreHistoryBox.values);

  void _recalculateOverallScore() {
    int totalLeft = 0;
    int totalRight = 0;
    for (var scoreEntry in _scoreHistoryBox.values) {
      totalLeft += scoreEntry.left;
      totalRight += scoreEntry.right;
    }
    _currentOverallScore = Score(left: totalLeft, right: totalRight);
  }

  Future<void> addScoreEntry(Score newEntry) async {
    await _scoreHistoryBox.add(newEntry);
    _recalculateOverallScore();
    notifyListeners();
  }

  Future<void> editScoreEntryAt(int indexInList, Score updatedEntry) async {
    if (indexInList >= 0 && indexInList < _scoreHistoryBox.length) {
      await _scoreHistoryBox.putAt(indexInList, updatedEntry);
      _recalculateOverallScore();
      notifyListeners();
    }
  }

  Future<void> deleteScoreEntryAt(int indexInList) async {
    if (indexInList >= 0 && indexInList < _scoreHistoryBox.length) {
      await _scoreHistoryBox.deleteAt(indexInList);
      _recalculateOverallScore();
      notifyListeners();
    }
  }

  Future<void> resetGame() async {
    await _scoreHistoryBox.clear();
    _recalculateOverallScore();
    notifyListeners();
  }

  Future<void> finishGame() async {
    await resetGame();
  }
}
