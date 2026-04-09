import 'package:hive/hive.dart';

part 'reminder_settings.g.dart';

@HiveType(typeId: 3)
class ReminderSettings extends HiveObject {
  @HiveField(0)
  int intervalMinutes;

  @HiveField(1)
  DateTime startTime;

  @HiveField(2)
  DateTime endTime;

  @HiveField(3)
  bool isEnabled;

  ReminderSettings({
    required this.intervalMinutes,
    required this.startTime,
    required this.endTime,
    required this.isEnabled,
  });
}
