import 'package:hive/hive.dart';

part 'streak_model.g.dart';

@HiveType(typeId: 2)
class StreakModel extends HiveObject {
  @HiveField(0)
  int currentStreak;

  @HiveField(1)
  DateTime lastCompletedDate;

  @HiveField(2)
  int bestStreak;

  StreakModel({
    required this.currentStreak,
    required this.lastCompletedDate,
    this.bestStreak = 0,
  });
}
