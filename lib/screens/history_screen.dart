import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/hydration_provider.dart';
import '../theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Today\'s History')),
      body: Consumer<HydrationProvider>(
        builder: (context, hydration, child) {
          final logs = hydration.todaysLogs;
          logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          
          if (logs.isEmpty) {
            return Center(
              child: Text(
                'No water logged yet today.\nKeep hydrating! 💧',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, color: AppTheme.backgroundDark.withOpacity(0.5), fontWeight: FontWeight.w500),
              ).animate().fade(duration: 500.ms).scale(begin: const Offset(0.9, 0.9)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              final timeStr = DateFormat.jm().format(log.timestamp);
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Dismissible(
                  key: ValueKey(log.key),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => hydration.deleteLogByKey(log.key),
                  background: Container(
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 32),
                  ),
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppTheme.primaryAqua.withOpacity(0.2), shape: BoxShape.circle),
                        child: const Icon(Icons.water_drop_rounded, color: AppTheme.primaryAqua),
                      ),
                      title: Text('${log.amountMl} ml', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      subtitle: Text('Logged at $timeStr', style: TextStyle(color: AppTheme.backgroundDark.withOpacity(0.5))),
                    ),
                  ),
                ).animate().fade(delay: (index * 50).ms).slideX(begin: 0.1),
              );
            },
          );
        },
      ),
    );
  }
}
