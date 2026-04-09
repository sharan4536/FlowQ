import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/settings_provider.dart';
import '../providers/hydration_provider.dart';
import '../models/reminder_settings.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _editGoal(BuildContext context) async {
    final settingsProv = context.read<SettingsProvider>();
    final controller = TextEditingController(text: settingsProv.settings.goalMl.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white.withOpacity(0.95),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Edit Daily Goal'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Goal (ml)', 
            suffixText: 'ml',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(controller.text);
              if (val != null && val > 0) {
                 settingsProv.updateGoal(val);
                 context.read<HydrationProvider>().setGoal(val);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          )
        ],
      )
    );
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final settingsProv = context.read<SettingsProvider>();
    final current = isStartTime ? settingsProv.reminders.startTime : settingsProv.reminders.endTime;
    
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primaryAqua, surface: Colors.white),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      final now = DateTime.now();
      final newTime = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
      if (isStartTime) {
        settingsProv.updateReminderTimes(newTime, settingsProv.reminders.endTime);
      } else {
        settingsProv.updateReminderTimes(settingsProv.reminders.startTime, newTime);
      }
    }
  }

  Future<void> _editInterval(BuildContext context) async {
    final settingsProv = context.read<SettingsProvider>();
    final currentVal = settingsProv.reminders.intervalMinutes;
    int selectedVal = currentVal;
    final customController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white.withOpacity(0.95),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text('Reminder Interval'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [30, 60, 120, 180].map((val) {
                      return ChoiceChip(
                        label: Text(val == 60 ? '1 hour' : val == 120 ? '2 hours' : val == 180 ? '3 hours' : '$val mins'),
                        selected: selectedVal == val,
                        selectedColor: AppTheme.primaryAqua.withOpacity(0.3),
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() => selectedVal = val);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('Or Custom (mins):', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: customController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Custom Interval',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onChanged: (val) {
                       final parsed = int.tryParse(val);
                       if (parsed != null && parsed > 0) {
                         setDialogState(() => selectedVal = parsed);
                       }
                    },
                  )
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    settingsProv.updateReminderInterval(selectedVal);
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                )
              ],
            );
          }
        );
      }
    );
  }

  int _calculateRemindersCount(ReminderSettings s) {
    if (s.intervalMinutes <= 0 || !s.isEnabled) return 0;
    
    DateTime start = s.startTime;
    DateTime end = s.endTime;
    
    if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
      end = end.add(const Duration(days: 1));
    }
    
    final diff = end.difference(start).inMinutes;
    return (diff / s.intervalMinutes).floor();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<SettingsProvider>(
        builder: (context, provider, child) {
          final s = provider.settings;
          final reminders = provider.reminders;
          final timeFormat = DateFormat.jm();
          
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text('GENERAL', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.5)),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.flag_rounded, color: AppTheme.primaryBlue),
                  ),
                  title: const Text('Daily Hydration Goal', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${s.goalMl} ml'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.blueGrey),
                  onTap: () => _editGoal(context),
                ),
              ).animate().fade().slideY(begin: 0.1),
              
              const SizedBox(height: 32),
              
              const Text('REMINDERS', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.5)),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                       contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                       secondary: Container(
                         padding: const EdgeInsets.all(10),
                         decoration: BoxDecoration(color: AppTheme.primaryTeal.withOpacity(0.1), shape: BoxShape.circle),
                         child: const Icon(Icons.notifications_active_rounded, color: AppTheme.primaryTeal),
                       ),
                       title: const Text('Enable Reminders', style: TextStyle(fontWeight: FontWeight.w600)),
                       value: reminders.isEnabled,
                       onChanged: (val) => provider.toggleReminders(val),
                       activeColor: AppTheme.primaryAqua,
                    ),
                    if (reminders.isEnabled) ...[
                      const Divider(height: 1, indent: 70, endIndent: 20),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.wb_sunny_rounded, color: Colors.orange),
                        ),
                        title: const Text('Start Time', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(timeFormat.format(reminders.startTime)),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.blueGrey),
                        onTap: () => _selectTime(context, true),
                      ),
                      const Divider(height: 1, indent: 70, endIndent: 20),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Colors.indigo.withOpacity(0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.nights_stay_rounded, color: Colors.indigo),
                        ),
                        title: const Text('End Time', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(timeFormat.format(reminders.endTime)),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.blueGrey),
                        onTap: () => _selectTime(context, false),
                      ),
                      const Divider(height: 1, indent: 70, endIndent: 20),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.timer_rounded, color: AppTheme.primaryBlue),
                        ),
                        title: const Text('Reminder Interval', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(reminders.intervalMinutes == 0 ? 'Disabled' : 'Every ${reminders.intervalMinutes} mins'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.blueGrey),
                        onTap: () => _editInterval(context),
                      ),
                      const Divider(height: 1, indent: 20, endIndent: 20),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'You will receive ${_calculateRemindersCount(reminders)} reminders daily.',
                          style: const TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      )
                    ]
                  ],
                ),
              ).animate().fade(delay: 200.ms).slideY(begin: 0.1),
            ],
          );
        },
      ),
    );
  }
}
