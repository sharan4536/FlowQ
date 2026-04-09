import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/hydration_provider.dart';
import '../theme.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Weekly Analytics')),
      body: Consumer<HydrationProvider>(
        builder: (context, hydration, child) {
          final now = DateTime.now();
          final List<BarChartGroupData> barGroups = [];
          
          for (int i = 0; i < 7; i++) {
            final date = now.subtract(Duration(days: 6 - i));
            final logs = hydration.getLogsForDate(date);
            final consumedStr = logs.fold<int>(0, (sum, log) => sum + log.amountMl);
            
            barGroups.add(
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: consumedStr.toDouble(),
                    color: AppTheme.primaryAqua,
                    width: 20,
                    borderRadius: BorderRadius.circular(8),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: hydration.dailyGoalMl.toDouble(),
                      color: AppTheme.primaryBlue.withOpacity(0.05),
                    ),
                  )
                ],
              )
            );
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 24.0, bottom: 120.0),
              child: Column(
                children: [
                  SizedBox(
                    height: 280,
                    child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: hydration.dailyGoalMl.toDouble() * 1.5,
                          barTouchData: BarTouchData(enabled: false),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                                  final todayIndex = now.weekday - 1;
                                  final idx = (todayIndex - 6 + value.toInt()) % 7;
                                  final d = idx < 0 ? idx + 7 : idx;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(days[d], style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.backgroundDark.withOpacity(0.6))),
                                  );
                                },
                              )
                            ),
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          barGroups: barGroups,
                        )
                      ).animate().fade(duration: 800.ms).slideY(begin: 0.1),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: const Icon(Icons.flag_rounded, color: AppTheme.primaryBlue, size: 36),
                    title: const Text('Daily Goal', style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: Text('${hydration.dailyGoalMl} ml', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal)),
                  ),
                ).animate().fade(delay: 200.ms).slideY(begin: 0.1),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: const Icon(Icons.local_fire_department_rounded, color: Colors.orangeAccent, size: 36),
                    title: const Text('Current Streak', style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: Text('${hydration.currentStreak} Days', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orangeAccent)),
                  ),
                ).animate().fade(delay: 300.ms).slideY(begin: 0.1),
                const SizedBox(height: 24),
                _BadgesSection(bestStreak: hydration.bestStreak).animate().fade(delay: 400.ms).slideY(begin: 0.1),
              ],
            ),
          ));
        },
      ),
    );
  }
}

class _BadgesSection extends StatelessWidget {
  final int bestStreak;
  const _BadgesSection({required this.bestStreak});

  @override
  Widget build(BuildContext context) {
    final badges = [
      {'title': 'First Drops', 'days': 3, 'icon': Icons.water_drop_outlined},
      {'title': '1 Week', 'days': 7, 'icon': Icons.calendar_today_rounded},
      {'title': 'Habit', 'days': 14, 'icon': Icons.sync_rounded},
      {'title': 'Hydration Pro', 'days': 30, 'icon': Icons.stars_rounded},
      {'title': 'Master', 'days': 100, 'icon': Icons.emoji_events_rounded},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8.0, bottom: 12.0),
          child: Text('Achievements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        ),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: badges.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final badge = badges[index];
              final targetDays = badge['days'] as int;
              final isUnlocked = bestStreak >= targetDays;
              
              return _BadgeItem(
                title: badge['title'] as String,
                icon: badge['icon'] as IconData,
                targetDays: targetDays,
                isUnlocked: isUnlocked,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BadgeItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final int targetDays;
  final bool isUnlocked;

  const _BadgeItem({required this.title, required this.icon, required this.targetDays, required this.isUnlocked});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      decoration: BoxDecoration(
        color: isUnlocked ? AppTheme.primaryAqua.withOpacity(0.15) : Colors.grey.shade200.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked ? AppTheme.primaryAqua.withOpacity(0.5) : Colors.transparent,
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon, 
            color: isUnlocked ? AppTheme.primaryBlue : Colors.grey.shade400,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isUnlocked ? AppTheme.backgroundDark : Colors.grey.shade500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '$targetDays Days',
            style: TextStyle(
              fontSize: 10,
              color: isUnlocked ? AppTheme.primaryTeal : Colors.grey.shade400,
            ),
          )
        ],
      ),
    );
  }
}
