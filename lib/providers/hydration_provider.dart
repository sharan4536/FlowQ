import 'package:flutter/material.dart';
import '../models/water_log_model.dart';
import '../models/streak_model.dart';
import '../services/hive_service.dart';

class HydrationProvider extends ChangeNotifier {
  int _dailyGoalMl = 2000;

  HydrationProvider() {
    _checkStreak();
  }

  int get dailyGoalMl => _dailyGoalMl;

  void setGoal(int goal) {
    _dailyGoalMl = goal;
    _checkStreak();
    notifyListeners();
  }

  List<WaterLogModel> getLogsForDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return HiveService.getWaterLogBox().values.where((log) => log.date == d).toList();
  }

  List<WaterLogModel> get todaysLogs {
    return getLogsForDate(DateTime.now());
  }

  int get todaysConsumed {
    return todaysLogs.fold(0, (sum, log) => sum + log.amountMl);
  }

  double get todaysProgress {
    if (_dailyGoalMl == 0) return 0;
    return (todaysConsumed / _dailyGoalMl).clamp(0.0, 1.0);
  }

  void addWater(int amountMl) {
    final now = DateTime.now();
    final log = WaterLogModel(
      date: DateTime(now.year, now.month, now.day),
      amountMl: amountMl,
      timestamp: now,
    );
    HiveService.getWaterLogBox().add(log);
    _updateStreakOnAdd();
    notifyListeners();
  }

  void deleteLogByKey(dynamic key) {
    HiveService.getWaterLogBox().delete(key);
    _checkStreak(); // Re-evaluate if falling below goal
    notifyListeners();
  }

  void _updateStreakOnAdd() {
    if (todaysConsumed >= _dailyGoalMl) {
      final streakBox = HiveService.getStreakBox();
      StreakModel streak;

      if (streakBox.isEmpty) {
        streak = StreakModel(currentStreak: 1, lastCompletedDate: _today(), bestStreak: 1);
        streakBox.add(streak);
      } else {
        streak = streakBox.getAt(0)!;
        if (streak.lastCompletedDate != _today()) {
           if (streak.lastCompletedDate == _today().subtract(const Duration(days: 1))) {
             streak.currentStreak += 1;
           } else {
             streak.currentStreak = 1;
           }
           if (streak.currentStreak > streak.bestStreak) {
             streak.bestStreak = streak.currentStreak;
           }
           streak.lastCompletedDate = _today();
           streak.save();
        }
      }
    }
  }

  void _checkStreak() {
    final streakBox = HiveService.getStreakBox();
    if (streakBox.isEmpty) return;
    
    final streak = streakBox.getAt(0)!;

    if (todaysConsumed < _dailyGoalMl && streak.lastCompletedDate == _today()) {
      streak.lastCompletedDate = _today().subtract(const Duration(days: 1));
      streak.currentStreak = (streak.currentStreak > 0) ? streak.currentStreak - 1 : 0;
      streak.save();
    }
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  int get currentStreak {
    final box = HiveService.getStreakBox();
    if (box.isEmpty) return 0;
    
    final streak = box.getAt(0)!;
    final yesterday = _today().subtract(const Duration(days: 1));

    if (streak.lastCompletedDate != _today() && streak.lastCompletedDate != yesterday) {
      return 0; // Lost streak
    }
    return streak.currentStreak;
  }

  int get bestStreak {
    final box = HiveService.getStreakBox();
    if (box.isEmpty) return 0;
    return box.getAt(0)!.bestStreak;
  }
}
