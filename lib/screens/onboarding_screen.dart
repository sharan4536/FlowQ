import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _goalController = TextEditingController(text: '2000');

  void _calculateGoal() {
    final weight = double.tryParse(_weightController.text);
    if (weight != null && weight > 0) {
      // General rule: weight in kg * 35ml
      final suggestedGoal = (weight * 35).round();
      _goalController.text = suggestedGoal.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset('assets/logo.png', width: 120, height: 120),
              const SizedBox(height: 24),
              const Text(
                'Welcome to FlowQ',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.backgroundDark),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Let\'s set your daily hydration goal',
                style: TextStyle(fontSize: 16, color: AppTheme.backgroundDark.withOpacity(0.6)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              TextField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Body Weight (kg) - Optional',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calculate, color: AppTheme.primaryAqua),
                    onPressed: _calculateGoal,
                  ),
                ),
                onChanged: (_) => _calculateGoal(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _goalController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Daily Goal (ml)',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryAqua,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  elevation: 8,
                  shadowColor: AppTheme.primaryAqua.withOpacity(0.5),
                ),
                onPressed: () async {
                  final goal = int.tryParse(_goalController.text) ?? 2000;
                  final settings = context.read<SettingsProvider>();
                  await settings.updateGoal(goal);
                  await settings.completeOnboarding();
                },
                child: const Text('Start Tracking', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      ),
    );
  }
}
