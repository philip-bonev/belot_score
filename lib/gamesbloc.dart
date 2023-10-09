import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:belot_score/Score.dart';

class GamesBloc {
  int index = 0;
  Score score = Score(left: 0, right: 0);
  late Box<Score> boxScore;

  GamesBloc() {
    WidgetsFlutterBinding.ensureInitialized();
    boxScore = Hive.box<Score>('scoreBox');
    if (boxScore.length > 0) {
      for (int iter = 0; iter < boxScore.length; iter++) {
        var tmp = boxScore.getAt(iter);
        if (tmp == null) {
          continue;
        }
        score.left += tmp.left;
        score.left += tmp.left;
      }
    }
  }

  Box<Score> getBoxScore() {
    return boxScore;
  }

  void add(Score value) {
    index++;
    boxScore.put(index, value);
    score.left += value.left;
    score.right += value.right;
  }

  void edit(int selected, Score value) {
    if (selected == 0) {
      return;
    }
    final tmp = boxScore.getAt(selected);
    if (tmp != null) {
      score.left -= tmp.left;
      score.right -= tmp.right;
      score.left += value.left;
      score.right += value.right;
      boxScore.putAt(selected, value);
    }
  }

  void reset() {
    index = 0;
    score.left = 0;
    score.right = 0;
    boxScore.clear();
  }

  void finishGame() {
    reset();
  }

  void delete(int selected) {
    if (selected == 0) {
      return;
    }
    final tmp = boxScore.getAt(selected);
    if (tmp != null) {
      score.left -= tmp.left;
      score.right -= tmp.right;
      boxScore.deleteAt(selected);
    }
  }
}
