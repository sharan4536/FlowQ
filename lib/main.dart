import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';
import 'providers/hydration_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_screen.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await HiveService.initHive();
  await NotificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()..init()),
        ChangeNotifierProxyProvider<SettingsProvider, HydrationProvider>(
          create: (_) => HydrationProvider(),
          update: (_, settings, hydration) {
            if (settings.isReady) {
              hydration?.setGoal(settings.settings.goalMl);
            }
            return hydration!;
          },
        ),
      ],
      child: const FlowQApp(),
    ),
  );
}

class FlowQApp extends StatelessWidget {
  const FlowQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlowQ',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          if (!settings.isReady) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (settings.isFirstLaunch) {
            return const OnboardingScreen();
          }
          return const MainScreen();
        },
      ),
    );
  }
}
