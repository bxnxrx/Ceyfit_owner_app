import 'package:flutter/material.dart';
import 'gym_owner_dashboard.dart';
import 'login_page.dart';

void main() {
  runApp(const CeyFitApp());
}

class CeyFitApp extends StatelessWidget {
  const CeyFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CeyFit Owner',
      themeMode: ThemeMode.dark,
      theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
      darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: true),

      // If you start from the login page:
      home: const LoginPage(),

      // Make sure THIS route goes to the real dashboard:
      routes: {
        '/dashboard': (_) => const GymOwnerDashboard(),
      },
    );
  }
}
