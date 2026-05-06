import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../models/user_model.dart';
import '../../controllers/student_controller.dart';
import '../../controllers/teacher_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  
  final _studentCtrl = StudentController();
  final _teacherCtrl = TeacherController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService.currentUser;
    _nameCtrl.text = user?.name ?? '';
    _emailCtrl.text = user?.email ?? '';
    if (user?.role == 'student') {
      _studentCtrl.loadDashboard();
    } else if (user?.role == 'teacher') {
      _teacherCtrl.loadDashboard();
    }
  }

  Future<void> _updateProfile() async {
    final user = AuthService.currentUser;
    if (user == null || _nameCtrl.text.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      await ProfileService.updateProfile(user.id, _nameCtrl.text);
      
      AuthService.updateCurrentUser(UserModel(
        id: user.id,
        name: _nameCtrl.text,
        email: user.email,
        role: user.role,
        avatarUrl: user.avatarUrl,
      ));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật hồ sơ thành công!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _changePassword() async {
    if (_newPassCtrl.text.isEmpty) return;
    if (_newPassCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mật khẩu xác nhận không khớp')));
      return;
    }
    if (_newPassCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mật khẩu mới phải từ 6 ký tự')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ProfileService.changePassword(_newPassCtrl.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đổi mật khẩu thành công!')));
        _newPassCtrl.clear();
        _oldPassCtrl.clear();
        _confirmPassCtrl.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final isStudent = user?.role == 'student';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildMainProfileCard(user),
              const SizedBox(height: 24),
              _buildAccountInfoCard(),
              const SizedBox(height: 24),
              _buildEditProfileCard(),
              const SizedBox(height: 24),
              _buildChangePasswordCard(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Hồ sơ cá nhân', 
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.chu, letterSpacing: -1)),
        const SizedBox(height: 4),
        Text('Tài khoản / Hồ sơ', 
          style: TextStyle(fontSize: 13, color: AppColors.chuPhu.withOpacity(0.6), fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildMainProfileCard(UserModel? user) {
    final initials = (user?.name ?? '?').split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase();
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          // Blue Banner + Avatar
          Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 120,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)]),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
              ),
              Positioned(
                bottom: -35,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.xanhChinh,
                    child: Text(initials, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 45),
          
          // Identity
          Text(user?.name ?? 'Người dùng', 
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.chu)),
          Text(user?.email ?? '', 
            style: const TextStyle(fontSize: 14, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge(Icons.person, user?.role == 'student' ? 'Học sinh' : 'Giáo viên', const Color(0xFFEFF6FF), const Color(0xFF2563EB)),
              const SizedBox(width: 8),
              _buildBadge(Icons.circle, 'Đang hoạt động', const Color(0xFFECFDF5), const Color(0xFF059669), isDot: true),
            ],
          ),
          
          const SizedBox(height: 24),
          const Divider(height: 1),
          
          // Statistics
          if (user?.role == 'student')
            ListenableBuilder(
              listenable: _studentCtrl,
              builder: (context, _) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        _buildStatItem('${_studentCtrl.tongLuotThi}', 'Lượt thi'),
                        const VerticalDivider(width: 1),
                        _buildStatItem('${_studentCtrl.tongDat}', 'Đạt yêu cầu'),
                        const VerticalDivider(width: 1),
                        _buildStatItem(_studentCtrl.diemTrungBinh.toStringAsFixed(1), 'Điểm TB'),
                      ],
                    ),
                  ),
                );
              }
            )
          else
            ListenableBuilder(
              listenable: _teacherCtrl,
              builder: (context, _) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        _buildStatItem('${_teacherCtrl.soLopHoc}', 'Lớp học'),
                        const VerticalDivider(width: 1),
                        _buildStatItem('${_teacherCtrl.soDeThis}', 'Đề thi'),
                        const VerticalDivider(width: 1),
                        _buildStatItem('${_teacherCtrl.soCauHoi}', 'Câu hỏi'),
                      ],
                    ),
                  ),
                );
              }
            ),
        ],
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label, Color bgColor, Color textColor, {bool isDot = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isDot ? 8 : 12, color: textColor),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.xanhChinh)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildAccountInfoCard() {
    return _buildCard(
      title: 'Thông tin tài khoản',
      icon: Icons.info_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('THAM GIA', '10/04/2026'),
          const SizedBox(height: 16),
          _buildInfoRow('CẬP NHẬT LẦN CUỐI', '10/04/2026 21:58'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.chuPhu.withOpacity(0.5))),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.chu)),
      ],
    );
  }

  Widget _buildEditProfileCard() {
    return _buildCard(
      title: 'Chỉnh sửa thông tin',
      icon: Icons.edit_outlined,
      child: Column(
        children: [
          _buildField('Họ và tên *', _nameCtrl, 'Vân nè'),
          const SizedBox(height: 16),
          _buildField('Email *', _emailCtrl, 'vanne@gmail.com', enabled: false),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _updateProfile,
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Lưu thay đổi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.xanhChinh,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChangePasswordCard() {
    return _buildCard(
      title: 'Đổi mật khẩu',
      icon: Icons.lock_outline_rounded,
      child: Column(
        children: [
          _buildField('Mật khẩu cũ *', _oldPassCtrl, 'Nhập mật khẩu hiện tại', isPass: true),
          const SizedBox(height: 16),
          _buildField('Mật khẩu mới *', _newPassCtrl, 'Tối thiểu 6 ký tự', isPass: true),
          const SizedBox(height: 16),
          _buildField('Xác nhận mật khẩu mới *', _confirmPassCtrl, 'Nhập lại mật khẩu mới', isPass: true),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _changePassword,
                  icon: const Icon(Icons.lock, size: 18),
                  label: const Text('Đổi mật khẩu'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cam,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Text('Mật khẩu tối thiểu 6 ký tự', style: TextStyle(fontSize: 12, color: AppColors.chuPhu))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.xanhChinh),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.chu)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, String hint, {bool isPass = false, bool enabled = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.chu)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          enabled: enabled,
          obscureText: isPass,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AppColors.chuPhu.withOpacity(0.4), fontSize: 14),
            filled: true,
            fillColor: enabled ? Colors.transparent : AppColors.nen,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
            suffixIcon: isPass ? Icon(Icons.visibility_outlined, size: 18, color: AppColors.chuPhu.withOpacity(0.5)) : null,
          ),
        ),
      ],
    );
  }
}
