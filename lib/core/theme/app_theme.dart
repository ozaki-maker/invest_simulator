import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const background = Color(0xFFF0F4F8);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFDDE3EC);
  static const textPrimary = Color(0xFF1A2332);
  static const textSecondary = Color(0xFF64748B);
  static const textMuted = Color(0xFF94A3B8);

  static const accent = Color(0xFF2563EB);
  static const optimistic = Color(0xFF16A34A);
  static const pessimistic = Color(0xFFDC2626);
  static const neutral = Color(0xFF64748B);
  static const invested = Color(0xFFCBD5E1);

  static const optimisticBg = Color(0xFFF0FDF4);
  static const optimisticBorder = Color(0xFFBBF7D0);
  static const centralBg = Color(0xFFEFF6FF);
  static const centralBorder = Color(0xFFBFDBFE);
  static const pessimisticBg = Color(0xFFFEF2F2);
  static const pessimisticBorder = Color(0xFFFECACA);
  static const investedBg = Color(0xFFF8FAFC);
  static const investedBorder = Color(0xFFE2E8F0);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      surface: AppColors.surface,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppColors.background,
    useMaterial3: true,
  );

  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.accent, width: 2),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
    ),
  );
}
