// ============================================================
// LAYER: View – GUI (Admin – Hồ sơ cá nhân)
// FILE:  lib/views/admin/admin_profile_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});
  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _oldPassCtrl  = TextEditingController();
  final _newPassCtrl  = TextEditingController();
  final _confPassCtrl = TextEditingController();

  bool _savingInfo = false;
  bool _savingPass = false;
  bool _showOldPass  = false;
  bool _showNewPass  = false;
  bool _showConfPass = false;

  String? _taoLuc;
  String? _capNhatLuc;

  @override
  void initState() {
    super.initState();
    final user = AuthService.currentUser;
    if (user != null) {
      _nameCtrl.text  = user.name;
      _emailCtrl.text = user.email;
      _loadTimestamps(user.email);
    }
  }

  Future<void> _loadTimestamps(String email) async {
    try {
      final data = await Supabase.instance.client
          .from('nguoi_dung')
          .select('tao_luc, cap_nhat_luc')
          .eq('email', email)
          .maybeSingle();
      if (data != null && mounted) {
        setState(() {
          _taoLuc     = data['tao_luc'] as String?;
          _capNhatLuc = data['cap_nhat_luc'] as String?;
        });
      }
    } catch (_) {}
  }

  String _formatDate(String? iso) {
    if (iso == null) return '—';
    try {
      final dt = DateTime.parse(iso);
      return DateFormat('dd/MM/yyyy HH:mm').format(dt);
    } catch (_) {
      return iso;
    }
  }

  String _roleName(String role) {
    switch (role) {
      case 'admin':   return 'Quản trị viên';
      case 'teacher': return 'Giáo viên';
      default:        return 'Học sinh';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    if (user == null) return const Center(child: Text('Chưa đăng nhập'));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Header ──
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            const Text('Hồ sơ cá nhân',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu)),
            const SizedBox(width: 12),
            Text('Tài khoản / Hồ sơ',
              style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
          ],
        ),
        const SizedBox(height: 20),

        // ── Profile Card ──
        Container(
          decoration: BoxDecoration(
            color: AppColors.nenTrang,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.vien.withOpacity(0.6)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(children: [
            // Blue banner
            Container(
              height: 80,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF60A5FA)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
            ),

            // Avatar overlapping banner
            Transform.translate(
              offset: const Offset(0, -30),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.xanhChinh, Color(0xFF60A5FA)]),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(color: AppColors.xanhChinh.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Center(child: Text(user.initials,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20))),
                  ),
                  const SizedBox(height: 12),
                  Text(user.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu)),
                  const SizedBox(height: 4),
                  Text(user.email,
                    style: const TextStyle(fontSize: 13, color: AppColors.chuPhu)),
                  const SizedBox(height: 10),
                  Row(children: [
                    _statusBadge('🔴', _roleName(user.role), const Color(0xFFDC2626), const Color(0xFFFEF2F2)),
                    const SizedBox(width: 10),
                    _statusBadge('🟢', 'Đang hoạt động', AppColors.xanhLa, AppColors.xanhLaNhat),
                  ]),
                ]),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 20),

        // ── Thông tin tài khoản ──
        _sectionCard(
          icon: Icons.info_outline,
          title: 'Thông tin tài khoản',
          iconColor: AppColors.xanhChinh,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _infoLabel('THAM GIA'),
            const SizedBox(height: 4),
            Text(_formatDate(_taoLuc),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.chu)),
            const SizedBox(height: 16),
            _infoLabel('CẬP NHẬT LẦN CUỐI'),
            const SizedBox(height: 4),
            Text(_formatDate(_capNhatLuc),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.chu)),
          ]),
        ),
        const SizedBox(height: 20),

        // ── Chỉnh sửa thông tin ──
        _sectionCard(
          icon: Icons.edit_outlined,
          title: 'Chỉnh sửa thông tin',
          iconColor: AppColors.tim,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _fieldLabel('Họ và tên', true),
            const SizedBox(height: 8),
            TextField(
              controller: _nameCtrl,
              style: const TextStyle(fontSize: 14),
              decoration: _inputDecoration('Nhập họ và tên'),
            ),
            const SizedBox(height: 16),
            _fieldLabel('Email', true),
            const SizedBox(height: 8),
            TextField(
              controller: _emailCtrl,
              style: const TextStyle(fontSize: 14),
              decoration: _inputDecoration('Nhập email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: _savingInfo
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.check, size: 18),
              label: const Text('Lưu thay đổi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.xanhChinh,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                elevation: 0,
              ),
              onPressed: _savingInfo ? null : _saveProfile,
            ),
          ]),
        ),
        const SizedBox(height: 20),

        // ── Đổi mật khẩu ──
        _sectionCard(
          icon: Icons.lock_outline,
          title: 'Đổi mật khẩu',
          iconColor: AppColors.cam,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _fieldLabel('Mật khẩu cũ', true),
            const SizedBox(height: 8),
            TextField(
              controller: _oldPassCtrl,
              obscureText: !_showOldPass,
              style: const TextStyle(fontSize: 14),
              decoration: _inputDecoration('Nhập mật khẩu hiện tại').copyWith(
                suffixIcon: IconButton(
                  icon: Icon(_showOldPass ? Icons.visibility_off : Icons.visibility, size: 20, color: AppColors.chuNhat),
                  onPressed: () => setState(() => _showOldPass = !_showOldPass),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _fieldLabel('Mật khẩu mới', true),
            const SizedBox(height: 8),
            TextField(
              controller: _newPassCtrl,
              obscureText: !_showNewPass,
              style: const TextStyle(fontSize: 14),
              decoration: _inputDecoration('Tối thiểu 6 ký tự').copyWith(
                suffixIcon: IconButton(
                  icon: Icon(_showNewPass ? Icons.visibility_off : Icons.visibility, size: 20, color: AppColors.chuNhat),
                  onPressed: () => setState(() => _showNewPass = !_showNewPass),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _fieldLabel('Xác nhận mật khẩu mới', true),
            const SizedBox(height: 8),
            TextField(
              controller: _confPassCtrl,
              obscureText: !_showConfPass,
              style: const TextStyle(fontSize: 14),
              decoration: _inputDecoration('Nhập lại mật khẩu mới').copyWith(
                suffixIcon: IconButton(
                  icon: Icon(_showConfPass ? Icons.visibility_off : Icons.visibility, size: 20, color: AppColors.chuNhat),
                  onPressed: () => setState(() => _showConfPass = !_showConfPass),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ElevatedButton.icon(
                  icon: _savingPass
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.lock_outline, size: 18),
                  label: const Text('Đổi mật khẩu'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cam,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    elevation: 0,
                  ),
                  onPressed: _savingPass ? null : _changePassword,
                ),
                Text('Mật khẩu tối thiểu 6 ký tự',
                  style: TextStyle(fontSize: 12, color: AppColors.chuNhat)),
              ],
            ),
          ]),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }

  // ── Helpers ──

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.vien.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.chu)),
        ]),
        const SizedBox(height: 18),
        child,
      ]),
    );
  }

  Widget _statusBadge(String emoji, String label, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 10)),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }

  Widget _infoLabel(String text) {
    return Text(text,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.chuPhu, letterSpacing: 0.5));
  }

  Widget _fieldLabel(String text, bool required) {
    return RichText(text: TextSpan(children: [
      TextSpan(text: text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chu)),
      if (required) const TextSpan(text: ' *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.doMau)),
    ]));
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.chuNhat),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      filled: true, fillColor: AppColors.nen,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.xanhChinh, width: 1.5)),
    );
  }

  // ── Actions ──

  Future<void> _saveProfile() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty) {
      _showSnack('Vui lòng nhập đầy đủ thông tin', isError: true);
      return;
    }
    setState(() => _savingInfo = true);
    try {
      final user = AuthService.currentUser!;
      await Supabase.instance.client.from('nguoi_dung').update({
        'ho_ten': _nameCtrl.text,
        'cap_nhat_luc': DateTime.now().toIso8601String(),
      }).eq('id', user.id);

      AuthService.updateCurrentUser(user.copyWith(name: _nameCtrl.text));
      _showSnack('Đã cập nhật thông tin thành công!');
      _loadTimestamps(user.email);
    } catch (e) {
      _showSnack('Lỗi: $e', isError: true);
    }
    setState(() => _savingInfo = false);
  }

  Future<void> _changePassword() async {
    if (_oldPassCtrl.text.isEmpty || _newPassCtrl.text.isEmpty || _confPassCtrl.text.isEmpty) {
      _showSnack('Vui lòng nhập đầy đủ thông tin', isError: true);
      return;
    }
    if (_newPassCtrl.text.length < 6) {
      _showSnack('Mật khẩu mới phải có ít nhất 6 ký tự', isError: true);
      return;
    }
    if (_newPassCtrl.text != _confPassCtrl.text) {
      _showSnack('Mật khẩu xác nhận không khớp', isError: true);
      return;
    }
    setState(() => _savingPass = true);
    try {
      // Verify old password by re-authenticating
      final user = AuthService.currentUser!;
      await Supabase.instance.client.auth.signInWithPassword(
        email: user.email,
        password: _oldPassCtrl.text,
      );
      // Update password
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: _newPassCtrl.text),
      );
      _oldPassCtrl.clear();
      _newPassCtrl.clear();
      _confPassCtrl.clear();
      _showSnack('Đổi mật khẩu thành công!');
    } on AuthException catch (e) {
      _showSnack('Mật khẩu cũ không đúng', isError: true);
    } catch (e) {
      _showSnack('Lỗi: $e', isError: true);
    }
    setState(() => _savingPass = false);
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.doMau : AppColors.xanhLa,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }
}
