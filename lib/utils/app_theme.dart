import 'package:flutter/material.dart';

class AppColors {
  // Putih Mutiara & Biru Futuristik
  static const Color primary = Color(0xFF0052CC);        // Biru Futuristik
  static const Color secondary = Color(0xFF0066FF);      // Biru Terang
  static const Color accent = Color(0xFF00A8FF);         // Biru Cyan
  static const Color highlight = Color(0xFFFF6B6B);      // Pink-Red
  static const Color surface = Color(0xFFFAFDFF);        // Putih Mutiara (lembut)
  static const Color background = Color(0xFFF0F6FF);     // Putih Mutiara (background)
  static const Color cardBackground = Color(0xFFFAFDFF); // Putih Mutiara (card)
  static const Color textPrimary = Color(0xFF0D1B2A);    // Biru Gelap
  static const Color textSecondary = Color(0xFF4A5568);  // Abu-abu Biru
  static const Color textHint = Color(0xFF9CA3AF);       // Abu-abu
  static const Color border = Color(0xFFE0EEFF);         // Border Biru Muda
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color chipUnselected = Color(0xFFEEF6FF);
  
  // Gradient
  static const Color gradientStart = Color(0xFF0052CC);
  static const Color gradientEnd = Color(0xFF00A8FF);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 2,
        shadowColor: Color(0x0A000000),
        iconTheme: IconThemeData(color: AppColors.primary, size: 24),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(
          color: AppColors.textHint,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
    );
  }
}