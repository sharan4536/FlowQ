import 'package:hive/hive.dart';

part 'water_log_model.g.dart';

@HiveType(typeId: 1)
class WaterLogModel extends HiveObject {
  @HiveField(0)
  DateTime date; // Truncated to day for easier querying (e.g. 2023-11-01 00:00:00)

  @HiveField(1)
  int amountMl;

  @HiveField(2)
  DateTime timestamp; // Exact time logged

  WaterLogModel({
    required this.date,
    required this.amountMl,
    required this.timestamp,
  });
}
