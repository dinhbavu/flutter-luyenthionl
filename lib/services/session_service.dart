// ============================================================
// LAYER: Service
// FILE:  lib/services/session_service.dart
// Quản lý "Ghi nhớ đăng nhập" bằng SharedPreferences
// ============================================================

import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const _keyRemember = 'remember_me';
  static const _keyEmail    = 'remembered_email';

  // ── Lưu trạng thái ghi nhớ ──
  static Future<void> saveRememberMe(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRemember, true);
    await prefs.setString(_keyEmail, email);
  }

  // ── Xóa trạng thái ghi nhớ ──
  static Future<void> clearRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRemember, false);
    await prefs.remove(_keyEmail);
  }

  // ── Kiểm tra có đang ghi nhớ không ──
  static Future<bool> isRemembered() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyRemember) ?? false;
  }

  // ── Lấy email đã lưu ──
  static Future<String?> getRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final remembered = prefs.getBool(_keyRemember) ?? false;
    if (!remembered) return null;
    return prefs.getString(_keyEmail);
  }
}
