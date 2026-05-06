// ============================================================
// FILE: lib/views/auth/register_screen.dart
// ============================================================
import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _nameCtrl   = TextEditingController();
  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _pass2Ctrl  = TextEditingController();
  final _controller = AuthController();
  final _formKey    = GlobalKey<FormState>();

  bool _hidePass  = true;
  bool _hidePass2 = true;
  String _selectedRole = 'student';

  late final AnimationController _anim;
  late final Animation<double>    _fadeIn;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeIn = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _anim.forward();
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _pass2Ctrl.dispose();
    _anim.dispose();
    super.dispose();
  }

  Future<void> _doRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passCtrl.text != _pass2Ctrl.text) {
      _showError('Mật khẩu xác nhận không khớp!');
      return;
    }
    final success = await _controller.register(
      hoTen:    _nameCtrl.text.trim(),
      email:    _emailCtrl.text.trim(),
      password: _passCtrl.text,
      role:     _selectedRole,
    );
    if (!mounted) return;
    if (!success) {
      _showError(_controller.errorMsg);
      return;
    }

    // Đăng ký thành công → Hiện dialog thông báo → Quay về login
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF22C55E), size: 48),
            ),
            const SizedBox(height: 16),
            const Text('Đăng ký thành công!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                    color: AppColors.chu)),
            const SizedBox(height: 8),
            Text(
              'Tài khoản ${_selectedRole == 'teacher' ? 'Giáo viên' : 'Học sinh'} '
              'đã được tạo. Vui lòng đăng nhập để tiếp tục.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.chuPhu),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop(); // Đóng dialog
                  Navigator.of(context).pop(); // Quay về login
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  backgroundColor: AppColors.xanhChinh,
                  elevation: 0,
                ),
                child: const Text('Đăng nhập ngay',
                    style: TextStyle(fontSize: 15,
                        fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.error_outline, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg)),
      ]),
      backgroundColor: AppColors.doMau,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  Widget _roleBox(String roleValue, String title, String subtitle, String emoji) {
    final isSel = _selectedRole == roleValue;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = roleValue),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: isSel ? AppColors.xanhChinh.withOpacity(0.06) : Colors.white,
            border: Border.all(
              color: isSel ? AppColors.xanhChinh : AppColors.vien, 
              width: isSel ? 1.5 : 1
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 8),
              Text(title, style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isSel ? AppColors.xanhChinh : AppColors.chu, 
                  fontSize: 14)),
              const SizedBox(height: 4),
              Text(subtitle, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: AppColors.chuPhu)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 440),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(.15),
                    blurRadius: 30, offset: const Offset(0, 15),
                  )],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Trở về trang chủ
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, size: 16, color: AppColors.xanhChinh),
                          label: const Text('Trở về trang chủ',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600, 
                                color: AppColors.xanhChinh, 
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.xanhChinh,
                              )),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Logo & Nhan de
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Hero(
                            tag: 'logo',
                            child: Container(
                              width: 50, height: 50,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppColors.xanhChinh, Color(0xFF60A5FA)],
                                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [BoxShadow(
                                  color: AppColors.xanhChinh.withOpacity(.35),
                                  blurRadius: 15, offset: const Offset(0, 6),
                                )],
                              ),
                              child: const Icon(Icons.school, color: Colors.white, size: 28),
                            ),
                          ),
                          const SizedBox(width: 14),
                          RichText(text: const TextSpan(
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 24,
                                fontWeight: FontWeight.w800, color: AppColors.chu),
                            children: [
                              TextSpan(text: 'Luyện Thi '),
                              TextSpan(text: 'Online', style: TextStyle(color: AppColors.xanhChinh)),
                            ],
                          )),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Tạo tài khoản
                      const Text('Tạo tài khoản', textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                              color: AppColors.chu)),
                      const SizedBox(height: 6),
                      const Text('Đăng ký để bắt đầu hành trình học tập.', textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
                      const SizedBox(height: 28),

                      // Bạn là:
                      const Text('Bạn là:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.chu)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _roleBox('student', 'Học sinh', 'Làm bài thi & luyện tập', '👨‍🎓'),
                          const SizedBox(width: 16),
                          _roleBox('teacher', 'Giáo viên', 'Tạo đề thi & quản lý', '👩‍🏫'),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Họ và tên
                      _label('Họ và tên'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDec(
                          hint: 'Nhập họ và tên...',
                          icon: Icons.person_outline,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Vui lòng nhập họ tên' : null,
                      ),
                      const SizedBox(height: 16),

                      // Email
                      _label('Email'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _inputDec(
                          hint: 'dinhbavu2k4@gmail.com',
                          icon: Icons.email_outlined,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Vui lòng nhập email';
                          if (!RegExp(r'^[\w.-]+@[\w.-]+\.\w+$').hasMatch(v.trim()))
                            return 'Email không hợp lệ';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Mật khẩu
                      _label('Mật khẩu'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _hidePass,
                        decoration: _inputDec(
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          suffix: IconButton(
                            icon: Icon(_hidePass
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                                size: 18, color: AppColors.chuPhu),
                            onPressed: () => setState(() => _hidePass = !_hidePass),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Vui lòng nhập mật khẩu';
                          if (v.length < 6) return 'Mật khẩu phải có ít nhất 6 ký tự';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Xác nhận mật khẩu
                      _label('Xác nhận mật khẩu'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _pass2Ctrl,
                        obscureText: _hidePass2,
                        decoration: _inputDec(
                          hint: 'Nhập lại mật khẩu',
                          icon: Icons.lock_outline,
                          suffix: IconButton(
                            icon: Icon(_hidePass2
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                                size: 18, color: AppColors.chuPhu),
                            onPressed: () => setState(() => _hidePass2 = !_hidePass2),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Vui lòng xác nhận mật khẩu';
                          if (v != _passCtrl.text) return 'Mật khẩu không khớp';
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),

                      // Nút đăng ký
                      ListenableBuilder(
                        listenable: _controller,
                        builder: (_, __) => ElevatedButton(
                          onPressed: _controller.isLoading ? null : _doRegister,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            backgroundColor: AppColors.xanhChinh,
                            elevation: 0,
                          ),
                          child: _controller.isLoading
                              ? const SizedBox(width: 20, height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Row(mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.person_add_alt_1_rounded,
                                        size: 18, color: Colors.white),
                                    SizedBox(width: 8),
                                    Text('Đăng ký tài khoản',
                                        style: TextStyle(fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white)),
                                  ]),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Link về đăng nhập
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text('Đã có tài khoản? ',
                            style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text('Đăng nhập',
                              style: TextStyle(fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.xanhChinh,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.xanhChinh,
                                  )),
                        ),
                      ]),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
          color: AppColors.chu));

  InputDecoration _inputDec({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 18, color: AppColors.chuPhu),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.xanhNhat.withOpacity(0.5), 
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.vien2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.vien2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.xanhChinh, width: 1.5),
      ),
    );
  }
}
