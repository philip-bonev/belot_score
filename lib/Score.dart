import 'package:hive/hive.dart';

part 'Score.g.dart';

@HiveType(typeId: 1)
class Score {
  Score({required this.left, required this.right});

  @HiveField(1)
  final int left;
  @HiveField(2)
  final int right;

  @override
  String toString() {
    return '$left:$right';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Score &&
          runtimeType == other.runtimeType &&
          left == other.left &&
          right == other.right;

  @override
  int get hashCode => left.hashCode ^ right.hashCode;
}
