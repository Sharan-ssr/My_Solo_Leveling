import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../features/splash/splash_page.dart';

class SoloTaskApp extends StatelessWidget {
  const SoloTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Solo Leveling',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const SplashPage(),
    );
  }
}
