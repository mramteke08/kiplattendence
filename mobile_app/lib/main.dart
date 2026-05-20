import 'package:flutter/material.dart';
import 'package:kiplpunch/screens/admin_dashboard_screen.dart';
import 'package:kiplpunch/screens/history_screen.dart';
import 'package:kiplpunch/screens/home_screen.dart';
import 'package:kiplpunch/screens/login_screen.dart';

void main() {
  runApp(const KiplPunchApp());
}

class KiplPunchApp extends StatelessWidget {
  const KiplPunchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF155EEF),
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KIPLPunch Attendance',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF6F8FB),
        appBarTheme: const AppBarTheme(centerTitle: false),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7DD3FC),
          brightness: Brightness.dark,
        ),
      ),
      home: const LoginScreen(),
      routes: {
        HomeScreen.routeName: (_) => const HomeScreen(),
        HistoryScreen.routeName: (_) => const HistoryScreen(),
        AdminDashboardScreen.routeName: (_) => const AdminDashboardScreen(),
      },
    );
  }
}
