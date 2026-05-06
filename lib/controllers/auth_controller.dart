import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  bool   _isLoading = false;
  String _errorMsg  = '';

  bool   get isLoading => _isLoading;
  String get errorMsg  => _errorMsg;

  // -------- Đăng nhập --------
  Future<UserModel?> login(String email, String password) async {
    return _run(() => AuthService.login(email, password));
  }

  // -------- Đăng ký — trả về true/false --------
  Future<bool> register({
    required String hoTen,
    required String email,
    required String password,
    String role = 'student',
  }) async {
    _isLoading = true;
    _errorMsg  = '';
    notifyListeners();

    bool success = false;
    try {
      success = await AuthService.register(
        hoTen: hoTen,
        email: email,
        password: password,
        role: role,
      );
    } catch (e) {
      _errorMsg = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  // -------- Quên mật khẩu: Gửi email (OTP) --------
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _errorMsg  = '';
    notifyListeners();

    bool success = false;
    try {
      await AuthService.resetPassword(email);
      success = true;
    } catch (e) {
      _errorMsg = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  // -------- Quên mật khẩu: Xác nhận mã OTP --------
  Future<bool> verifyOtp(String email, String otp) async {
    _isLoading = true;
    _errorMsg  = '';
    notifyListeners();

    bool success = false;
    try {
      success = await AuthService.verifyRecoveryOtp(email, otp);
      if (!success) _errorMsg = 'Mã xác nhận không đúng hoặc đã hết hạn';
    } catch (e) {
      _errorMsg = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  // -------- Quên mật khẩu: Cập nhật mật khẩu mới --------
  Future<bool> updatePassword(String newPassword) async {
    _isLoading = true;
    _errorMsg  = '';
    notifyListeners();

    bool success = false;
    try {
      await AuthService.updatePassword(newPassword);
      success = true;
    } catch (e) {
      _errorMsg = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  // -------- Đăng xuất --------
  Future<void> logout() async {
    await AuthService.logout();
    notifyListeners();
  }

  // -------- Helper --------
  Future<UserModel?> _run(Future<UserModel?> Function() fn) async {
    _isLoading = true;
    _errorMsg  = '';
    notifyListeners();

    UserModel? user;
    try {
      user = await fn();
      if (user == null) _errorMsg = 'Có lỗi xảy ra. Vui lòng thử lại!';
    } catch (e) {
      _errorMsg = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
    return user;
  }
}
