import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/reminder_settings.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  UserModel? _settings;
  ReminderSettings? _reminders;
  bool _isFirstLaunch = false;

  UserModel get settings => _settings!;
  ReminderSettings get reminders => _reminders!;

  bool get isReady => _settings != null && _reminders != null;
  bool get isFirstLaunch => _isFirstLaunch;

  Future<void> init() async {
    final userBox = HiveService.getUserBox();
    final reminderBox = HiveService.getReminderBox();
    
    if (userBox.isEmpty) {
      _isFirstLaunch = true;
      final now = DateTime.now();
      _settings = UserModel(
        goalMl: 2000,
        wakeTime: DateTime(now.year, now.month, now.day, 8, 0),
        sleepTime: DateTime(now.year, now.month, now.day, 22, 0),
        reminderIntervalMinutes: 60,
      );
      await userBox.add(_settings!);
    } else {
      _settings = userBox.getAt(0);
    }

    if (reminderBox.isEmpty) {
      final now = DateTime.now();
      _reminders = ReminderSettings(
        intervalMinutes: _settings?.reminderIntervalMinutes ?? 60,
        startTime: _settings?.wakeTime ?? DateTime(now.year, now.month, now.day, 8, 0),
        endTime: _settings?.sleepTime ?? DateTime(now.year, now.month, now.day, 22, 0),
        isEnabled: true,
      );
      await reminderBox.add(_reminders!);
    } else {
      _reminders = reminderBox.getAt(0);
    }
    
    await NotificationService.scheduleReminders(_reminders!);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _isFirstLaunch = false;
    notifyListeners();
  }

  Future<void> updateGoal(int ml) async {
    _settings?.goalMl = ml;
    await _settings?.save();
    notifyListeners();
  }

  Future<void> toggleReminders(bool enabled) async {
    _reminders?.isEnabled = enabled;
    await _reminders?.save();
    await NotificationService.scheduleReminders(_reminders!);
    notifyListeners();
  }

  Future<void> updateReminderTimes(DateTime start, DateTime end) async {
    _reminders?.startTime = start;
    _reminders?.endTime = end;
    await _reminders?.save();
    await NotificationService.scheduleReminders(_reminders!);
    notifyListeners();
  }

  Future<void> updateReminderInterval(int minutes) async {
    _reminders?.intervalMinutes = minutes;
    await _reminders?.save();
    await NotificationService.scheduleReminders(_reminders!);
    notifyListeners();
  }
}
