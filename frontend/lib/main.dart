import 'package:flutter/material.dart';
import 'package:blablacar_ru/core/theme/app_theme.dart';
import 'package:blablacar_ru/features/onboarding/presentation/welcome_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BlaBlaCarApp());
}

class BlaBlaCarApp extends StatelessWidget {
  const BlaBlaCarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Путь (БЛАБЛАКАР.РУ)',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
    );
  }
}

