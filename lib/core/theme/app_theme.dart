import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF0B1220);
  static const panel = Color(0xFF121D2E);
  static const panel2 = Color(0xFF19283B);
  static const teal = Color(0xFF36D6C3);
  static const muted = Color(0xFF91A1B7);

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: teal,
      brightness: Brightness.dark,
      surface: panel,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme.copyWith(
        primary: teal,
        secondary: const Color(0xFF70A9FF),
        surface: panel,
      ),
      scaffoldBackgroundColor: navy,
      cardColor: panel,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panel2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
