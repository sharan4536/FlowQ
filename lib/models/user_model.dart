import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  int goalMl;

  @HiveField(1)
  DateTime wakeTime;

  @HiveField(2)
  DateTime sleepTime;

  @HiveField(3)
  int reminderIntervalMinutes;

  UserModel({
    required this.goalMl,
    required this.wakeTime,
    required this.sleepTime,
    required this.reminderIntervalMinutes,
  });
}
