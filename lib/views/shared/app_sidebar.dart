// ============================================================
// LAYER: View – Shared GUI Component
// FILE:  lib/views/shared/app_sidebar.dart
// Thanh sidebar dùng chung, cấu hình theo role
// ============================================================

import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class SidebarItem {
  final IconData icon;
  final String   label;
  final int      index;

  const SidebarItem({required this.icon, required this.label, required this.index});
}

class AppSidebar extends StatelessWidget {
  final int           currentIndex;
  final List<SidebarItem> items;
  final Function(int) onItemSelected;

  const AppSidebar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    // Split items into categories if teacher
    final bool isTeacher = user?.role == 'teacher';
    
    // Giảng dạy: 0, 1, 2, 3, 4
    // Tài khoản: 5
    final giangDayItems = isTeacher ? items.where((i) => i.index < 5).toList() : items;
    final taiKhoanItems = isTeacher ? items.where((i) => i.index >= 5).toList() : [];

    return Container(
      width: 260,
      color: const Color(0xFF0F172A), // Deep Navy
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo Section
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.xanhChinh,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(color: AppColors.xanhChinh.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: const Icon(Icons.school, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
                    children: [
                      TextSpan(text: 'Luyện Thi '),
                      TextSpan(text: 'Online', style: TextStyle(color: Color(0xFF3B82F6))),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // User Profile Card
          if (user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3B82F6),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          user.initials,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _roleName(user.role),
                            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Menu Sections
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                if (isTeacher) ...[
                  _buildSectionTitle('GIẢNG DẠY'),
                  ...giangDayItems.map((item) => _buildMenuItem(item)),
                  const SizedBox(height: 20),
                  _buildSectionTitle('TÀI KHOẢN'),
                  ...taiKhoanItems.map((item) => _buildMenuItem(item)),
                ] else ...[
                  ...items.map((item) => _buildMenuItem(item)),
                ],
              ],
            ),
          ),

          // Logout Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: ListTile(
              onTap: () {
                AuthService.logout();
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
              },
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              leading: Icon(Icons.logout_rounded, color: Colors.white.withOpacity(0.4), size: 20),
              title: Text(
                'Đăng xuất',
                style: TextStyle(color: Colors.white.withOpacity(0.4), fontWeight: FontWeight.w600, fontSize: 14),
              ),
              dense: true,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(0.3),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildMenuItem(SidebarItem item) {
    final isActive = item.index == currentIndex;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: () => onItemSelected(item.index),
        selected: isActive,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: Colors.transparent,
        selectedTileColor: const Color(0xFF2563EB),
        leading: Icon(
          item.icon,
          color: isActive ? Colors.white : Colors.white.withOpacity(0.4),
          size: 22,
        ),
        title: Text(
          item.label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white.withOpacity(0.5),
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        dense: true,
      ),
    );
  }

  String _roleName(String role) {
    switch (role) {
      case 'admin':
        return 'Quản trị viên';
      case 'teacher':
        return 'Giáo viên';
      default:
        return 'Học sinh';
    }
  }
}
