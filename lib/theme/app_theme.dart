import 'package:flutter/material.dart';

/// Theme màu sắc LittleCat Maths
/// Dựa trên UI thực tế: gradient pastel, màu tươi sáng, friendly cho trẻ em
class AppColors {
  // ── Primary palette ─────────────────────────────────────
  static const pink = Color(0xFFFF6B9D);
  static const purple = Color(0xFF9B59B6);
  static const blue = Color(0xFF3B82F6);
  static const teal = Color(0xFF14B8A6);
  static const green = Color(0xFF22C55E);
  static const amber = Color(0xFFF59E0B);
  static const orange = Color(0xFFF97316);
  static const red = Color(0xFFEF4444);

  // ── Background ───────────────────────────────────────────
  static const bgLight = Color(0xFFF8F6FF);  // tím nhạt như web
  static const bgCard = Color(0xFFFFFFFF);
  static const bgOverlay = Color(0xFFF1EEFF);

  // ── Question type colors (theo màu thẻ từ ảnh) ──────────
  static const additionColor = Color(0xFFFF6B9D);   // hồng — cộng
  static const subtractionColor = Color(0xFF3B82F6); // xanh — trừ
  static const hiddenColor = Color(0xFF9B59B6);      // tím — có ẩn số

  // ── UI elements ─────────────────────────────────────────
  static const checkButtonColor = Color(0xFFFF6B9D); // nút CHECK! đỏ hồng
  static const hintOnColor = Color(0xFFFF6B9D);
  static const hintOffColor = Color(0xFF22C55E);
  static const scoreColor = Color(0xFFF59E0B);       // sao vàng

  // ── Text ────────────────────────────────────────────────
  static const textPrimary = Color(0xFF1E1B3A);
  static const textSecondary = Color(0xFF6B7280);
  static const textOnPrimary = Colors.white;

  // ── Answer choices ───────────────────────────────────────
  static const choiceDefault = Color(0xFFFFFFFF);
  static const choiceSelected = Color(0xFF3B82F6);
  static const choiceCorrect = Color(0xFF22C55E);
  static const choiceWrong = Color(0xFFEF4444);

  // ── Level group colors ───────────────────────────────────
  static const group1Color = Color(0xFF22C55E);  // Lv.1–3: xanh lá
  static const group2Color = Color(0xFF3B82F6);  // Lv.4–6: xanh dương
  static const group3Color = Color(0xFFEF4444);  // Lv.7–9: đỏ cam
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: 'Nunito',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.pink,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.bgLight,
        cardTheme: const CardThemeData(
          color: AppColors.bgCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.checkButtonColor,
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: AppColors.checkButtonColor.withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
          headlineMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      );
}

/// Text styles cho phương trình toán
class MathTextStyles {
  static const equationNumber = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 52,
    fontWeight: FontWeight.w800,
    color: AppColors.blue,
  );

  static const equationOperator = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 48,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const hiddenBox = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 48,
    fontWeight: FontWeight.w800,
    color: AppColors.blue,
  );

  static const choiceNumber = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 24,
    fontWeight: FontWeight.w800,
  );
}
