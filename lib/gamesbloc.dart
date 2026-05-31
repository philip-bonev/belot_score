import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:belot_score/Score.dart';

const String SCORE_BOX_NAME = 'scoreBox';

class GamesBloc with ChangeNotifier {
  Score currentOverallScore = Score(left: 0, right: 0);
  late Box<Score> _scoreHistoryBox;

  GamesBloc() {
    _scoreHistoryBox = Hive.box<Score>(SCORE_BOX_NAME);
    _recalculateOverallScore();
  }

  void _recalculateOverallScore() {
    int totalLeft = 0;
    int totalRight = 0;
    for (var scoreEntry in _scoreHistoryBox.values) {
      totalLeft += scoreEntry.left;
      totalRight += scoreEntry.right;
    }
    currentOverallScore = Score(left: totalLeft, right: totalRight);
  }

  Box<Score> get scoreHistoryBox => _scoreHistoryBox;
  List<Score> get allScores => List.unmodifiable(_scoreHistoryBox.values);

  Future<void> addScoreEntry(Score newEntry) async {
    await _scoreHistoryBox.add(newEntry);
    currentOverallScore = Score(
      left: currentOverallScore.left + newEntry.left,
      right: currentOverallScore.right + newEntry.right,
    );
    notifyListeners();
  }

  Future<void> editScoreEntry(int entryKey, Score updatedEntry) async {
    final Score? existingEntry = _scoreHistoryBox.get(entryKey);

    if (existingEntry != null) {
      await _scoreHistoryBox.put(entryKey, updatedEntry);
      int newOverallLeft =
          currentOverallScore.left - existingEntry.left + updatedEntry.left;
      int newOverallRight =
          currentOverallScore.right - existingEntry.right + updatedEntry.right;
      currentOverallScore = Score(left: newOverallLeft, right: newOverallRight);
      notifyListeners();
    }
  }

  Future<void> editScoreEntryAt(int indexInList, Score updatedEntry) async {
    if (indexInList >= 0 && indexInList < _scoreHistoryBox.length) {
      final Score? existingEntry = _scoreHistoryBox.getAt(indexInList);

      if (existingEntry != null) {
        await _scoreHistoryBox.putAt(indexInList, updatedEntry);
        int newOverallLeft =
            currentOverallScore.left - existingEntry.left + updatedEntry.left;
        int newOverallRight = currentOverallScore.right -
            existingEntry.right +
            updatedEntry.right;
        currentOverallScore =
            Score(left: newOverallLeft, right: newOverallRight);
        notifyListeners();
      }
    }
  }

  Future<void> resetGame() async {
    currentOverallScore = Score(left: 0, right: 0);
    await _scoreHistoryBox.clear();
    notifyListeners();
  }

  Future<void> finishGame() async {
    await resetGame();
  }

  Future<void> deleteScoreEntry(int entryKey) async {
    final Score? entryToDelete = _scoreHistoryBox.get(entryKey);

    if (entryToDelete != null) {
      await _scoreHistoryBox.delete(entryKey);
      currentOverallScore = Score(
        left: currentOverallScore.left - entryToDelete.left,
        right: currentOverallScore.right - entryToDelete.right,
      );
      notifyListeners();
    }
  }

  Future<void> deleteScoreEntryAt(int indexInList) async {
    if (indexInList >= 0 && indexInList < _scoreHistoryBox.length) {
      final Score? entryToDelete = _scoreHistoryBox.getAt(indexInList);

      if (entryToDelete != null) {
        await _scoreHistoryBox.deleteAt(indexInList);
        currentOverallScore = Score(
          left: currentOverallScore.left - entryToDelete.left,
          right: currentOverallScore.right - entryToDelete.right,
        );
        notifyListeners();
      }
    }
  }

}
