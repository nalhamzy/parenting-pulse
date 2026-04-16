import 'package:flutter/material.dart';

/// Parenting Pulse — warm, nurturing palette.
/// Inspired by soft pastels that read as calm, safe, and premium.
class AppTheme {
  // Core palette
  static const bg = Color(0xFFFFF8F2);        // warm cream
  static const surface = Color(0xFFFFFFFF);
  static const card = Color(0xFFFFFDFA);
  static const ink = Color(0xFF2B2118);       // deep warm brown
  static const mute = Color(0xFF8A7B6D);      // warm gray
  static const outline = Color(0xFFECE3D9);

  // Accents
  static const coral = Color(0xFFF27A6C);     // love / highlights
  static const sage = Color(0xFF7FB28F);      // growth / milestones
  static const sun = Color(0xFFF2C14E);       // joy / rewards
  static const sky = Color(0xFF7EB8DA);       // calm / routines
  static const lilac = Color(0xFFB69FD4);     // reflection / journal

  // Moods 1..5
  static const moodColors = [
    Color(0xFFE57373), // rough
    Color(0xFFFFB74D), // tough
    Color(0xFFFFD54F), // okay
    Color(0xFF81C784), // good
    Color(0xFF4FC3F7), // great
  ];

  static const moodEmojis = ['😞', '😕', '😐', '🙂', '😄'];
  static const moodLabels = ['Rough', 'Tough', 'Okay', 'Good', 'Great'];

  // Gradients
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE4D6), Color(0xFFFFF8F2)],
  );

  static const coralGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF9A8B), Color(0xFFF27A6C)],
  );

  static const sageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFA5D1B1), Color(0xFF7FB28F)],
  );

  static const sunGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD98E), Color(0xFFF2C14E)],
  );

  static const skyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB0D6EC), Color(0xFF7EB8DA)],
  );

  static const lilacGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD2C2E6), Color(0xFFB69FD4)],
  );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.light(
          primary: coral,
          secondary: sage,
          surface: surface,
          onSurface: ink,
          outline: outline,
        ),
        textTheme: const TextTheme(
          displayMedium: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: ink,
            height: 1.1,
            letterSpacing: -0.5,
          ),
          headlineMedium: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: ink,
            letterSpacing: -0.3,
          ),
          headlineSmall: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
          bodyLarge: TextStyle(fontSize: 16, color: ink, height: 1.4),
          bodyMedium: TextStyle(fontSize: 14, color: mute, height: 1.4),
          labelLarge: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: ink,
          ),
        ),
        cardTheme: const CardThemeData(
          color: card,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            side: BorderSide(color: outline),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
      );
}
