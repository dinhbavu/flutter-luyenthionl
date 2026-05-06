// ============================================================
// LAYER: Constants / Theme
// FILE:  lib/constants/app_theme.dart
// Chứa toàn bộ màu sắc, kiểu chữ, border-radius dùng chung
// ============================================================

import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static const xanhDam    = Color(0xFF0F172A);
  static const xanhChinh  = Color(0xFF2563EB);
  static const xanhHover  = Color(0xFF1D4ED8);
  static const xanhNhat   = Color(0xFFEFF6FF);

  // Accent
  static const cam        = Color(0xFFF97316);
  static const camNhat    = Color(0xFFFFF7ED);
  static const xanhLa     = Color(0xFF059669);
  static const xanhLaNhat = Color(0xFFECFDF5);
  static const doMau      = Color(0xFFDC2626);
  static const doNhat     = Color(0xFFFEF2F2);
  static const tim        = Color(0xFF7C3AED);
  static const timNhat    = Color(0xFFF5F3FF);
  static const vang       = Color(0xFFD97706);
  static const vangNhat   = Color(0xFFFFFBEB);

  // Neutral
  static const nen        = Color(0xFFF0F4F8);
  static const nenTrang   = Color(0xFFFFFFFF);
  static const vien       = Color(0xFFE2E8F0);
  static const vien2      = Color(0xFFF1F5F9);
  static const chu        = Color(0xFF0F172A);
  static const chuPhu     = Color(0xFF64748B);
  static const chuNhat    = Color(0xFF94A3B8);

  // Sidebar colors
  static const sidebarNen       = Color(0xFF0F172A);
  static const sidebarText      = Color(0xFFCBD5E1);
  static const sidebarActive    = Color(0xFF2563EB);
  static const sidebarSubText   = Color(0xFF64748B);
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.nen,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.xanhChinh,
        surface: AppColors.nen,
      ),
    );
    return base.copyWith(
      // textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.nenTrang,
        foregroundColor: AppColors.chu,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.chu,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.xanhChinh,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.nenTrang,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.vien, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.vien, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.xanhChinh, width: 2),
        ),
        hintStyle: const TextStyle(color: AppColors.chuNhat, fontSize: 13.5),
      ),
    );
  }
}
