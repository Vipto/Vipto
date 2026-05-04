import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  static const Color vBlue = Color(0xFF1E3A8A);
  static const Color vDark = Color(0xFF0F172A);
  static const Color vLight = Color(0xFFEFF6FF);
  static const Color vBorder = Color(0xFFBFDBFE);
  static const Color vMid = Color(0xFF3B82F6);
  static const Color vGray = Color(0xFFF1F5F9);
  static const Color vText = Color(0xFF0F172A);
  static const Color vSub = Color(0xFF64748B);
  static const Color vGreen = Color(0xFF10B981);
  static const Color vAmber = Color(0xFFF59E0B);
  static const Color vRed = Color(0xFFEF4444);
  static const Color vGreenLight = Color(0xFFD1FAE5);
  static const Color vGreenDark = Color(0xFF065F46);
  static const Color vBlueDark = Color(0xFF1D4ED8);
  static const Color vSlate = Color(0xFFCBD5E1);
  static const Color vBorderLight = Color(0xFFE2E8F0);
  static const Color white = Color(0xFFFFFFFF);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.vBlue,
        primary: AppColors.vBlue,
      ),
      scaffoldBackgroundColor: AppColors.vGray,
      fontFamily: 'SF Pro Display',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.vBlue,
        foregroundColor: AppColors.white,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: AppColors.vDark,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppColors.vText,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: AppColors.vText,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.vText,
        ),
        titleMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.vText,
        ),
        titleSmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.vText,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.vText,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.vSub,
        ),
        labelSmall: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w400,
          color: AppColors.vSub,
        ),
      ),
    );
  }
}
