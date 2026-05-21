// lib/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.orange,
      primary: const Color(0xFFFF6D2E),
      brightness: Brightness.light,
    ),
    textTheme: GoogleFonts.sansitaTextTheme(), // Matching the 'sans-serif' aesthetic
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.orange,
      primary: const Color(0xFFFF6D2E),
      brightness: Brightness.dark,
    ),
    textTheme: GoogleFonts.sansitaTextTheme(),
  );
}