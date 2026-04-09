import 'package:flutter/material.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'history_screen.dart';
import 'analytics_screen.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(key: ValueKey(0)),
    const HistoryScreen(key: ValueKey(1)),
    const AnalyticsScreen(key: ValueKey(2)),
    const SettingsScreen(key: ValueKey(3)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppTheme.backgroundLight,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(animation),
            child: child,
          ),
        ),
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryBlue.withOpacity(0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
               _NavBarItem(icon: Icons.water_drop_rounded, isSelected: _currentIndex == 0, onTap: () => setState(() => _currentIndex = 0)),
               _NavBarItem(icon: Icons.history_rounded, isSelected: _currentIndex == 1, onTap: () => setState(() => _currentIndex = 1)),
               _NavBarItem(icon: Icons.bar_chart_rounded, isSelected: _currentIndex == 2, onTap: () => setState(() => _currentIndex = 2)),
               _NavBarItem(icon: Icons.settings_rounded, isSelected: _currentIndex == 3, onTap: () => setState(() => _currentIndex = 3)),
            ]
          )
        )
      )
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  
  const _NavBarItem({required this.icon, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryAqua.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(
          icon, 
          color: isSelected ? AppTheme.primaryAqua : Colors.blueGrey.withOpacity(0.4),
          size: isSelected ? 28 : 26,
        ),
      ),
    );
  }
}
