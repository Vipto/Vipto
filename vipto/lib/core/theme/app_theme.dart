import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color vBlue = Color(0xFF1E3A8A);
  static const Color vBlueLight = Color(0xFF3B5FC0);
  static const Color vBluePale = Color(0xFFDBEAFE);
  static const Color vGray = Color(0xFFF8FAFC);
  static const Color vSlate = Color(0xFFF1F5F9);
  static const Color vText = Color(0xFF0F172A);
  static const Color vSub = Color(0xFF64748B);
  static const Color vBorderLight = Color(0xFFE2E8F0);
  static const Color vGreen = Color(0xFF10B981);
  static const Color vGreenLight = Color(0xFFD1FAE5);
  static const Color vGreenDark = Color(0xFF065F46);
  static const Color vOrange = Color(0xFFF59E0B);
  static const Color vRed = Color(0xFFEF4444);
  static const Color vWhite = Colors.white;
}

class AppTheme {
  AppTheme._();

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        fontFamily: 'SF Pro Display',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.vBlue,
          primary: AppColors.vBlue,
        ),
        scaffoldBackgroundColor: AppColors.vGray,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.vBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.vBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.vSlate,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.vBorderLight, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.vBlue, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          hintStyle: const TextStyle(color: AppColors.vSub, fontSize: 14),
        ),
      );
}
