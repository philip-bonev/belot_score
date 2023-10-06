import 'package:hive/hive.dart';

part 'Score.g.dart';

@HiveType(typeId: 1)
class Score {
  Score({required this.left, required this.right});

  @HiveField(1)
  int left;
  @HiveField(2)
  int right;

  @override
  String toString() {
    return "$left:$right";
  }
}
