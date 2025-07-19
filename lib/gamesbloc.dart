import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:belot_score/Score.dart'; // Ensure Score is defined

const String SCORE_BOX_NAME = 'scoreBox'; // Define box name as a constant

class GamesBloc with ChangeNotifier {
  Score currentOverallScore = Score(left: 0, right: 0);
  late Box<Score> _scoreHistoryBox;

  GamesBloc() {
    _scoreHistoryBox = Hive.box<Score>(SCORE_BOX_NAME);
    _recalculateOverallScore();
  }

  void _recalculateOverallScore() {
    currentOverallScore = Score(left: 0, right: 0);
    for (var scoreEntry in _scoreHistoryBox.values) {
      currentOverallScore.left += scoreEntry.left;
      currentOverallScore.right += scoreEntry.right;
    }
  }

  Box<Score> get scoreHistoryBox => _scoreHistoryBox;
  List<Score> get allScores => List.unmodifiable(_scoreHistoryBox.values);

  Future<void> addScoreEntry(Score newEntry) async {
    await _scoreHistoryBox.add(newEntry);
    currentOverallScore.left += newEntry.left;
    currentOverallScore.right += newEntry.right;
    notifyListeners();
  }

  Future<void> editScoreEntry(int entryKey, Score updatedEntry) async {
    final Score? existingEntry = _scoreHistoryBox.get(entryKey);
    if (existingEntry != null) {
      // Adjust overall score before putting the new one
      currentOverallScore.left -= existingEntry.left;
      currentOverallScore.right -= existingEntry.right;
      currentOverallScore.left += updatedEntry.left;
      currentOverallScore.right += updatedEntry.right;

      await _scoreHistoryBox.put(entryKey, updatedEntry);
      notifyListeners();
    }
  }

  Future<void> editScoreEntryAt(int indexInList, Score updatedEntry) async {
    if (indexInList >= 0 && indexInList < _scoreHistoryBox.length) {
      final Score? existingEntry = _scoreHistoryBox.getAt(indexInList);
      if (existingEntry != null) {
        currentOverallScore.left -= existingEntry.left;
        currentOverallScore.right -= existingEntry.right;
        currentOverallScore.left += updatedEntry.left;
        currentOverallScore.right += updatedEntry.right;

        await _scoreHistoryBox.putAt(indexInList, updatedEntry);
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
    await resetGame(); // resetGame already notifies
  }

  Future<void> deleteScoreEntry(int entryKey) async {
    final Score? entryToDelete = _scoreHistoryBox.get(entryKey);
    if (entryToDelete != null) {
      currentOverallScore.left -= entryToDelete.left;
      currentOverallScore.right -= entryToDelete.right;
      await _scoreHistoryBox.delete(entryKey);
      notifyListeners();
    }
  }

  // If deleting by list index
  Future<void> deleteScoreEntryAt(int indexInList) async {
    if (indexInList >= 0 && indexInList < _scoreHistoryBox.length) {
      final Score? entryToDelete = _scoreHistoryBox.getAt(indexInList);
      if (entryToDelete != null) {
        // Should always be non-null if index is valid
        currentOverallScore.left -= entryToDelete.left;
        currentOverallScore.right -= entryToDelete.right;
        await _scoreHistoryBox.deleteAt(indexInList);
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
