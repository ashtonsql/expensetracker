import 'package:flutter/material.dart';
import 'ui/dashboard.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Material 3 theme (dark-first). We’ll swap in your exact palette next.
    final theme = ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme(
    brightness: Brightness.light,

    primary: Color(0xFF8B4A35),        // warm brown
    onPrimary: Colors.white,

    secondary: Color(0xFFA98272),      // tan
    onSecondary: Colors.white,

    error: Colors.red,
    onError: Colors.white,

    background: Color(0xFFF3EFC5),     // banana cream
    onBackground: Color(0xFF4B2A1F),

    surface: Color(0xFFF7F4D8),        // lighter cream
    onSurface: Color(0xFF4B2A1F),
  ),

  scaffoldBackgroundColor: const Color(0xFFF3EFC5),

  cardTheme: const CardThemeData(
    color: Color(0xFFE5DE9E), // soft banana for cards
    elevation: 0,
  ),
);

      


    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: theme,
      home: const DashboardScreen(),
    );
  }
}
