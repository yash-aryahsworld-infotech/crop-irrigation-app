import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'Screens/splash_screen.dart';
import 'Screens/prediction_screen.dart';

void main() {
  runApp(const IrrigationApp());
}

class IrrigationApp extends StatelessWidget {
  const IrrigationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Irrigation Predictor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const PredictionScreen(),
      },
    );
  }
}

// --- SCREEN IMPLEMENTATION ---

