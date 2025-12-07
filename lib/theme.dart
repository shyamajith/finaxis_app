// lib/theme.dart
import 'package:flutter/material.dart';

// --- Colors ---
const Color kBlack = Color(0xFF0A0A0A);
const Color kOffBlack = Color(0xFF0F0F0F);
const Color kGold = Color(0xFFFFC857); // gold-ish
const Color kGoldDark = Color(0xFFB58100);

// --- Gradients ---
final LinearGradient kGoldGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    kGold,
    kGoldDark,
  ],
);

// --- Common paddings / sizes (exported for reuse) ---
const double kPaddingSmall = 8.0;
const double kPadding = 16.0;
const double kCornerRadius = 12.0;

// --- Text styles (using fallback font; your pubspec already contains Poppins if assets present) ---
final TextTheme _textTheme = const TextTheme(
  titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
  titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  bodyMedium: TextStyle(fontSize: 14),
  bodySmall: TextStyle(fontSize: 12),
);

// --- App theme (dark) ---
final ThemeData finaxisTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: kBlack,
  primaryColor: kGold,
  splashColor: kGold.withOpacity(0.12),
  highlightColor: kGold.withOpacity(0.08),
  appBarTheme: const AppBarTheme(
    backgroundColor: kBlack,
    elevation: 0,
    foregroundColor: Colors.white,
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.black,
    selectedItemColor: kGold,
    unselectedItemColor: Colors.grey.shade500,
  ),
  textTheme: _textTheme.apply(
    bodyColor: Colors.white,
    displayColor: Colors.white,
  ),
  iconTheme: const IconThemeData(color: Colors.white70),
  // small button style used across screens
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kGold,
      foregroundColor: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: kGold,
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
  ),
);

// small helpers you can import from theme.dart
BoxDecoration goldCardDecoration({double radius = 16}) => BoxDecoration(
      color: kOffBlack,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: kGold.withOpacity(0.95), width: 1.2),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 8, offset: const Offset(0, 6)),
      ],
    );
