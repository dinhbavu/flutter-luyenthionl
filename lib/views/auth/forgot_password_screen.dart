// ============================================================
// FILE: lib/views/auth/forgot_password_screen.dart
// Cấu trúc 3 bước: 1 (Email) -> 2 (OTP) -> 3 (Mật khẩu mới)
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/services.dart';
import '../../constants/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/snackbar_helper.dart';

enum ResetStep { email, otp, newPassword, success }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  final _controller = AuthController();
  final _formKey    = GlobalKey<FormState>();

  ResetStep _currentStep = ResetStep.email;

  // Controllers
  final _emailCtrl    = TextEditingController();
  final _otpCtrl      = TextEditingController();
  final _newPassCtrl  = TextEditingController();
  final _confirmCtrl  = TextEditingController();

  bool _obscurePass    = true;
  bool _obscureConfirm = true;

  late final AnimationController _anim;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeIn = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _anim.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    _anim.dispose();
    super.dispose();
  }

  // --- Handlers ---
  Future<void> _handleSendEmail() async {
    if (!_formKey.currentState!.validate()) return;
    
    final success = await _controller.forgotPassword(_emailCtrl.text.trim());
    if (!mounted) return;

    if (success) {
      setState(() => _currentStep = ResetStep.otp);
      _anim.reset();
      _anim.forward();
      SnackBarHelper.showSuccess(context, 'Đã gửi mã OTP gồm 6 chữ số đến email của bạn!');
    } else {
      SnackBarHelper.showError(
        context,
        _controller.errorMsg.isNotEmpty ? _controller.errorMsg : 'Lỗi gửi mã. Vui lòng thử lại!',
      );
    }
  }

  Future<void> _handleVerifyOtp() async {
    if (_otpCtrl.text.trim().length != 8) {
      SnackBarHelper.showError(context, 'Vui lòng nhập đủ 8 số OTP');
      return;
    }

    final success = await _controller.verifyOtp(
      _emailCtrl.text.trim(),
      _otpCtrl.text.trim(),
    );
    if (!mounted) return;

    if (success) {
      setState(() => _currentStep = ResetStep.newPassword);
      _anim.reset();
      _anim.forward();
      SnackBarHelper.showSuccess(context, 'Xác minh thành công. Hãy nhập mật khẩu mới!');
    } else {
       SnackBarHelper.showError(
        context,
        _controller.errorMsg.isNotEmpty ? _controller.errorMsg : 'Mã OTP không hợp lệ!',
      );
    }
  }

  Future<void> _handleUpdatePassword() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await _controller.updatePassword(_newPassCtrl.text);
    if (!mounted) return;

    if (success) {
      setState(() => _currentStep = ResetStep.success);
      _anim.reset();
      _anim.forward();
    } else {
      SnackBarHelper.showError(
        context,
        _controller.errorMsg.isNotEmpty ? _controller.errorMsg : 'Cập nhật thất bại!',
      );
    }
  }

  // --- UI Elements ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.nen,
      body: FadeTransition(
        opacity: _fadeIn,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildHeaderIcon(),
                const SizedBox(height: 20),
                _buildTitle(),
                const SizedBox(height: 6),
                _buildSubtitle(),
                const SizedBox(height: 32),

                // ── Card ──
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: AppColors.nenTrang,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.vien),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.08),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: _buildCurrentStepContent(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderIcon() {
    IconData icon;
    List<Color> colors;
    
    switch (_currentStep) {
      case ResetStep.email:
        icon = Icons.mark_email_unread_rounded;
        colors = [AppColors.xanhChinh, const Color(0xFF60A5FA)];
        break;
      case ResetStep.otp:
        icon = Icons.domain_verification_rounded;
        colors = [Colors.orange, Colors.amber];
        break;
      case ResetStep.newPassword:
        icon = Icons.lock_reset_rounded;
        colors = [AppColors.tim, const Color(0xFFC084FC)];
        break;
      case ResetStep.success:
        icon = Icons.check_circle_rounded;
        colors = [AppColors.xanhLa, const Color(0xFF34D399)];
        break;
    }

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: colors[0].withOpacity(.35), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Icon(icon, color: Colors.white, size: 38),
    );
  }

  Widget _buildTitle() {
    String title;
    switch (_currentStep) {
      case ResetStep.email: title = 'Quên mật khẩu?'; break;
      case ResetStep.otp: title = 'Nhập mã OTP'; break;
      case ResetStep.newPassword: title = 'Mật khẩu mới'; break;
      case ResetStep.success: title = 'Thành công!'; break;
    }
    return Text(
      title,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.chu),
    );
  }

  Widget _buildSubtitle() {
    String sub;
    switch (_currentStep) {
      case ResetStep.email: sub = 'Nhập email để nhận mã xác nhận (OTP)'; break;
      case ResetStep.otp: sub = 'Chúng tôi đã gửi mã gồm 8 số vào email:\n${_emailCtrl.text}'; break;
      case ResetStep.newPassword: sub = 'Vui lòng thiết lập mật khẩu mới cho tài khoản của bạn'; break;
      case ResetStep.success: sub = 'Mật khẩu của bạn đã được thay đổi an toàn.'; break;
    }
    return Text(
      sub,
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.chuPhu, fontSize: 13.5, height: 1.5),
    );
  }

  Widget _buildCurrentStepContent() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_currentStep == ResetStep.email) _buildStepEmail(),
          if (_currentStep == ResetStep.otp) _buildStepOtp(),
          if (_currentStep == ResetStep.newPassword) _buildStepNewPassword(),
          if (_currentStep == ResetStep.success) _buildStepSuccess(),
          
          if (_currentStep != ResetStep.success) ...[
            const SizedBox(height: 20),
            const Divider(color: AppColors.vien),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: () {
                  if (_currentStep == ResetStep.email) {
                    Navigator.pop(context);
                  } else {
                    setState(() => _currentStep = ResetStep.email); // Cho phép quay lại bước lấy mã
                  }
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.arrow_back, size: 16, color: AppColors.chuPhu),
                    SizedBox(width: 6),
                    Text('Quay lại', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chuPhu)),
                  ],
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }

  // --- Step 1: Email ---
  Widget _buildStepEmail() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Email đăng ký', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chu)),
        const SizedBox(height: 7),
        TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'email@example.com', prefixIcon: Icon(Icons.email_outlined, size: 18, color: AppColors.chuPhu)),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Vui lòng nhập email';
            if (!RegExp(r'^[\w.-]+@[\w.-]+\.\w+$').hasMatch(v.trim())) return 'Email không hợp lệ';
            return null;
          },
          onFieldSubmitted: (_) => _handleSendEmail(),
        ),
        const SizedBox(height: 24),
        _buildSubmitButton(
          text: 'Nhận mã OTP',
          icon: Icons.send_rounded,
          onPressed: _handleSendEmail,
        ),
      ],
    );
  }

  // --- Step 2: OTP ---
  Widget _buildStepOtp() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        TextFormField(
          controller: _otpCtrl,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 8,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
          decoration: InputDecoration(
            counterText: "",
            hintText: '• • • • • • • •',
            hintStyle: TextStyle(color: AppColors.chuPhu.withOpacity(0.5)),
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.vien)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.orange, width: 2)),
          ),
          onChanged: (val) {
            if (val.length == 8) _handleVerifyOtp();
          },
        ),
        const SizedBox(height: 24),
        _buildSubmitButton(
          text: 'Xác nhận mã',
          icon: Icons.domain_verification_rounded,
          onPressed: _handleVerifyOtp,
          color: Colors.orange,
        ),
      ],
    );
  }

  // --- Step 3: New Password ---
  Widget _buildStepNewPassword() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Mật khẩu mới', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chu)),
        const SizedBox(height: 7),
        TextFormField(
          controller: _newPassCtrl,
          obscureText: _obscurePass,
          decoration: InputDecoration(
            hintText: 'Nhập mật khẩu mới',
            prefixIcon: const Icon(Icons.lock_outline, size: 18, color: AppColors.chuPhu),
            suffixIcon: IconButton(
              icon: Icon(_obscurePass ? Icons.visibility_off : Icons.visibility, color: AppColors.chuPhu, size: 20),
              onPressed: () => setState(() => _obscurePass = !_obscurePass),
            ),
          ),
          validator: (v) => (v == null || v.length < 6) ? 'Mật khẩu phải từ 6 ký tự' : null,
        ),
        const SizedBox(height: 16),
        const Text('Xác nhận mật khẩu', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chu)),
        const SizedBox(height: 7),
        TextFormField(
          controller: _confirmCtrl,
          obscureText: _obscureConfirm,
          decoration: InputDecoration(
            hintText: 'Nhập lại mật khẩu',
            prefixIcon: const Icon(Icons.lock_outline, size: 18, color: AppColors.chuPhu),
            suffixIcon: IconButton(
              icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility, color: AppColors.chuPhu, size: 20),
              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
          validator: (v) {
            if (v != _newPassCtrl.text) return 'Mật khẩu không trùng khớp';
            return null;
          },
          onFieldSubmitted: (_) => _handleUpdatePassword(),
        ),
        const SizedBox(height: 24),
        _buildSubmitButton(
          text: 'Lưu mật khẩu',
          icon: Icons.save_rounded,
          onPressed: _handleUpdatePassword,
          color: AppColors.tim,
        ),
      ],
    );
  }

  // --- Step 4: Success ---
  Widget _buildStepSuccess() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.xanhLa,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Đăng nhập ngay', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton({required String text, required IconData icon, required VoidCallback onPressed, Color color = AppColors.xanhChinh}) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (_, __) => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _controller.isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _controller.isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
        ),
      ),
    );
  }
}

