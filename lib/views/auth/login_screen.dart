// ============================================================
// FILE: lib/views/auth/login_screen.dart
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../services/session_service.dart';
import '../../utils/snackbar_helper.dart';
import '../admin/admin_dashboard.dart';
import '../teacher/teacher_dashboard.dart';
import '../student/student_dashboard.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? initError;
  const LoginScreen({super.key, this.initError});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _controller = AuthController();
  bool  _hidePassword = true;
  bool  _rememberMe   = false;

  late final AnimationController _anim;
  late final Animation<double>    _fadeIn;

  @override
  void initState() {
    super.initState();
    _anim   = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeIn = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _anim.forward();

    // Hiển thị lỗi Supabase nếu có (sau khi widget được build)
    if (widget.initError != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          SnackBarHelper.showWarning(context, 'Cảnh báo: ${widget.initError}');
        }
      });
    }

    // Load email đã lưu (ghi nhớ đăng nhập)
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final email = await SessionService.getRememberedEmail();
    if (email != null && mounted) {
      setState(() {
        _emailCtrl.text = email;
        _rememberMe = true;
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose(); _passCtrl.dispose(); _anim.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      SnackBarHelper.showError(context, 'Vui lòng nhập đầy đủ email và mật khẩu!');
      return;
    }
    final user = await _controller.login(
      _emailCtrl.text.trim(), _passCtrl.text,
    );
    if (!mounted) return;
    if (user == null) {
      SnackBarHelper.showError(context, _controller.errorMsg);
      return;
    }

    // Lưu hoặc xóa ghi nhớ đăng nhập
    if (_rememberMe) {
      await SessionService.saveRememberMe(_emailCtrl.text.trim());
    } else {
      await SessionService.clearRememberMe();
    }

    // Thông báo đăng nhập thành công
    if (mounted) {
      SnackBarHelper.showSuccess(context, 'Đăng nhập thành công! Xin chào ${user.name}');
    }

    Widget dest;
    if (user.isAdmin)        dest = const AdminDashboard();
    else if (user.isTeacher) dest = const TeacherDashboard();
    else                     dest = const StudentDashboard();

    Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (_) => dest));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.nen,
      body: FadeTransition(
        opacity: _fadeIn,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

              // ── Logo ──
              Hero(
                tag: 'logo',
                child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.xanhChinh, Color(0xFF60A5FA)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(
                      color: AppColors.xanhChinh.withOpacity(.35),
                      blurRadius: 20, offset: const Offset(0, 8),
                    )],
                  ),
                  child: const Icon(Icons.school, color: Colors.white, size: 38),
                ),
              ),
              const SizedBox(height: 20),
              RichText(text: TextSpan(
                style: const TextStyle(fontSize: 28,
                    fontWeight: FontWeight.w800, color: AppColors.chu),
                children: const [
                  TextSpan(text: 'Luyen'),
                  TextSpan(text: 'Thi', style: TextStyle(color: AppColors.xanhChinh)),
                  TextSpan(text: 'Onl'),
                ],
              )),
              const SizedBox(height: 6),
              const Text('Nền tảng luyện thi trực tuyến',
                  style: TextStyle(color: AppColors.chuPhu, fontSize: 13.5)),
              const SizedBox(height: 32),

              // ── Card đăng nhập ──
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.nenTrang,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.vien),
                  boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(.08),
                    blurRadius: 24, offset: const Offset(0, 8),
                  )],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  const Text('Đăng nhập',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                          color: AppColors.chu)),
                  const SizedBox(height: 4),
                  const Text('Nhập thông tin tài khoản để tiếp tục',
                      style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
                  const SizedBox(height: 24),

                  // Email
                  const Text('Email', style: TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w600, color: AppColors.chu)),
                  const SizedBox(height: 7),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'email@example.com',
                      prefixIcon: Icon(Icons.email_outlined, size: 18,
                          color: AppColors.chuPhu),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Mật khẩu
                  const Text('Mật khẩu', style: TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w600, color: AppColors.chu)),
                  const SizedBox(height: 7),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _hidePassword,
                    onSubmitted: (_) => _doLogin(),
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.lock_outline, size: 18,
                          color: AppColors.chuPhu),
                      suffixIcon: IconButton(
                        icon: Icon(_hidePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                            size: 18, color: AppColors.chuPhu),
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Ghi nhớ đăng nhập + Quên mật khẩu
                  Row(children: [
                    SizedBox(
                      width: 20, height: 20,
                      child: Checkbox(
                        value: _rememberMe,
                        onChanged: (v) => setState(() => _rememberMe = v ?? false),
                        activeColor: AppColors.xanhChinh,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('Ghi nhớ đăng nhập',
                        style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (_, a, __) => const ForgotPasswordScreen(),
                          transitionsBuilder: (_, anim, __, child) =>
                              FadeTransition(opacity: anim, child: child),
                          transitionDuration: const Duration(milliseconds: 300),
                        ),
                      ),
                      child: const Text('Quên mật khẩu?',
                          style: TextStyle(fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.xanhChinh)),
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // Nút đăng nhập
                  ListenableBuilder(
                    listenable: _controller,
                    builder: (_, __) => SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _controller.isLoading ? null : _doLogin,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _controller.isLoading
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Row(mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.login_rounded, size: 18, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text('Đăng nhập',
                                      style: TextStyle(fontSize: 15,
                                          fontWeight: FontWeight.w700)),
                                ]),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: AppColors.vien),
                  const SizedBox(height: 14),

                  // Link đăng ký
                  Center(
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('Chưa có tài khoản? ',
                          style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
                      GestureDetector(
                        onTap: () => Navigator.push(context,
                          PageRouteBuilder(
                            pageBuilder: (_, a, __) => const RegisterScreen(),
                            transitionsBuilder: (_, anim, __, child) =>
                                FadeTransition(opacity: anim, child: child),
                            transitionDuration: const Duration(milliseconds: 300),
                          ),
                        ),
                        child: const Text('Đăng ký ngay',
                            style: TextStyle(fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.xanhChinh)),
                      ),
                    ]),
                  ),

                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }


}
