// ============================================================
// LAYER: Utils
// FILE:  lib/utils/snackbar_helper.dart
// Helper hiển thị thông báo thành công / thất bại / cảnh báo
// ============================================================

import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

class SnackBarHelper {
  SnackBarHelper._();

  // ── Thành công ──
  static void showSuccess(BuildContext context, String message) {
    _show(context,
      message: message,
      icon: Icons.check_circle_rounded,
      backgroundColor: AppColors.xanhLa,
    );
  }

  // ── Thất bại ──
  static void showError(BuildContext context, String message) {
    _show(context,
      message: message,
      icon: Icons.error_rounded,
      backgroundColor: AppColors.doMau,
    );
  }

  // ── Cảnh báo ──
  static void showWarning(BuildContext context, String message) {
    _show(context,
      message: message,
      icon: Icons.warning_amber_rounded,
      backgroundColor: AppColors.cam,
    );
  }

  // ── Thông tin ──
  static void showInfo(BuildContext context, String message) {
    _show(context,
      message: message,
      icon: Icons.info_outline_rounded,
      backgroundColor: AppColors.xanhChinh,
    );
  }

  // ── Core ──
  static void _show(
    BuildContext context, {
    required String message,
    required IconData icon,
    required Color backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ]),
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      elevation: 6,
      duration: duration,
      dismissDirection: DismissDirection.horizontal,
    ));
  }
}
