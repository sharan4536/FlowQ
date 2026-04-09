import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import '../models/water_log_model.dart';
import '../models/streak_model.dart';
import '../models/reminder_settings.dart';

class HiveService {
  static const String userBoxName = 'userBox';
  static const String waterLogBoxName = 'waterLogBox';
  static const String streakBoxName = 'streakBox';
  static const String reminderBoxName = 'reminderBox';

  static Future<void> initHive() async {
    await Hive.initFlutter();
    
    // Register Adapters
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(WaterLogModelAdapter());
    Hive.registerAdapter(StreakModelAdapter());
    Hive.registerAdapter(ReminderSettingsAdapter());

    // Open Boxes
    await Hive.openBox<UserModel>(userBoxName);
    await Hive.openBox<WaterLogModel>(waterLogBoxName);
    await Hive.openBox<StreakModel>(streakBoxName);
    await Hive.openBox<ReminderSettings>(reminderBoxName);
  }

  // Specific helpers
  static Box<UserModel> getUserBox() => Hive.box<UserModel>(userBoxName);
  static Box<WaterLogModel> getWaterLogBox() => Hive.box<WaterLogModel>(waterLogBoxName);
  static Box<StreakModel> getStreakBox() => Hive.box<StreakModel>(streakBoxName);
  static Box<ReminderSettings> getReminderBox() => Hive.box<ReminderSettings>(reminderBoxName);
}
