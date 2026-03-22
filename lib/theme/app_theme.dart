import 'package:flutter/material.dart';

class T {
  static const Color bg        = Color(0xFFF5F6F8);
  static const Color bgCard    = Color(0xFFFFFFFF);
  static const Color bgSurface = Color(0xFFEEF0F4);
  static const Color primary   = Color(0xFF0D7B5F);
  static const Color primaryLt = Color(0xFFE8F5F1);
  static const Color accent    = Color(0xFF00C896);
  static const Color orange    = Color(0xFFFF6B2B);
  static const Color orangeLt  = Color(0xFFFFF0EA);
  static const Color red       = Color(0xFFEF4444);
  static const Color redLt     = Color(0xFFFEE2E2);
  static const Color blue      = Color(0xFF3B82F6);
  static const Color blueLt    = Color(0xFFEFF6FF);
  static const Color yellow    = Color(0xFFEAB308);
  static const Color yellowLt  = Color(0xFFFEF9C3);
  static const Color ink       = Color(0xFF0F1923);
  static const Color ink2      = Color(0xFF4B5563);
  static const Color ink3      = Color(0xFF9CA3AF);
  static const Color divider   = Color(0xFFE5E7EB);
  static const Color shadow    = Color(0x14000000);

  static const LinearGradient primaryGrad = LinearGradient(
    colors: [Color(0xFF0D7B5F), Color(0xFF00C896)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient orangeGrad = LinearGradient(
    colors: [Color(0xFFFF6B2B), Color(0xFFFFAA00)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient redGrad = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFFF6B6B)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static ThemeData get theme => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.light(
      primary: primary, secondary: accent,
      surface: bgCard, background: bg,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent, elevation: 0,
      iconTheme: IconThemeData(color: ink),
      titleTextStyle: TextStyle(
        color: ink, fontSize: 18,
        fontWeight: FontWeight.w700, letterSpacing: -0.3
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: ink, fontWeight: FontWeight.w800),
      bodyLarge:   TextStyle(color: ink),
      bodyMedium:  TextStyle(color: ink2),
    ),
    cardTheme: CardThemeData(
      color: bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: divider),
      ),
    ),
  );
}