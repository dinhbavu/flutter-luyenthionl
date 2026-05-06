// ============================================================
// LAYER: View – GUI (Admin – Dashboard)
// FILE:  lib/views/admin/admin_dashboard.dart
// ============================================================

import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/admin_controller.dart';
import '../../services/auth_service.dart';
import '../shared/app_sidebar.dart';
import '../shared/app_widgets.dart';
import 'admin_users_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_subjects_screen.dart'; // Ensure it's imported from its own file

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  final _ctrl = AdminController();

  final _sidebarItems = const [
    SidebarItem(icon: Icons.dashboard_outlined,     label: 'Tổng quan',       index: 0),
    SidebarItem(icon: Icons.people_outlined,        label: 'Người dùng',      index: 1),
    SidebarItem(icon: Icons.menu_book_outlined,     label: 'Môn học',         index: 2),
    SidebarItem(icon: Icons.bar_chart_outlined,     label: 'Báo cáo',         index: 3),
    SidebarItem(icon: Icons.person_outline,         label: 'Hồ sơ',          index: 4),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl.loadDashboard();
  }

  Widget _currentPage() {
    switch (_selectedIndex) {
      case 1: return AdminUsersScreen(controller: _ctrl);
      case 2: return AdminSubjectsScreen(adminController: _ctrl);
      case 3: return const AdminReportsScreen();
      case 4: return const AdminProfileScreen();
      default: return _buildDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 720;
    return Scaffold(
      backgroundColor: AppColors.nen,
      appBar: isWide ? null : AppBar(
        backgroundColor: AppColors.nenTrang,
        foregroundColor: AppColors.chu,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.xanhChinh, Color(0xFF60A5FA)]),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.school, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 10),
            RichText(text: const TextSpan(children: [
              TextSpan(text: 'Luyện Thi ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.chu)),
              TextSpan(text: 'Online', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.xanhChinh)),
            ])),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AvatarWidget(
              initials: AuthService.currentUser?.initials ?? 'A',
              size: 34,
            ),
          ),
        ],
      ),
      drawer: isWide ? null : Drawer(child: AppSidebar(
        currentIndex: _selectedIndex,
        items: _sidebarItems,
        onItemSelected: (i) {
          setState(() => _selectedIndex = i);
          Navigator.pop(context);
        },
      )),
      body: Row(children: [
        if (isWide) AppSidebar(
          currentIndex: _selectedIndex,
          items: _sidebarItems,
          onItemSelected: (i) => setState(() => _selectedIndex = i),
        ),
        Expanded(child: _currentPage()),
      ]),
    );
  }

  Widget _buildDashboard() {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (_, __) {
        if (_ctrl.loading) return const Center(child: CircularProgressIndicator(color: AppColors.cam));
        
        final latestUsers = _ctrl.userList.take(5).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Header
            Row(
              children: [
                const Text(
                  'Tổng quan hệ thống',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu),
                ),
                const SizedBox(width: 12),
                const AppBadge(
                  label: 'Quản trị viên',
                  color: AppColors.chuPhu,
                  bgColor: AppColors.vien2,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Stats Cards
            LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;
                final crossAxisCount = isMobile ? 1 : 2;
                final spacing = 14.0;
                final itemWidth = (constraints.maxWidth - (crossAxisCount - 1) * spacing) / crossAxisCount;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(width: itemWidth, child: StatCard(
                      label: 'Tổng người dùng', value: '${_ctrl.tongNguoiDung}',
                      icon: Icons.people_outlined, color: AppColors.xanhChinh, bgColor: AppColors.xanhNhat,
                    )),
                    SizedBox(width: itemWidth, child: StatCard(
                      label: 'Giáo viên', value: '${_ctrl.tongGiaoVien}',
                      icon: Icons.co_present, color: AppColors.cam, bgColor: AppColors.camNhat,
                    )),
                    SizedBox(width: itemWidth, child: StatCard(
                      label: 'Học sinh', value: '${_ctrl.tongHocSinh}',
                      icon: Icons.school_outlined, color: AppColors.tim, bgColor: AppColors.timNhat,
                    )),
                    SizedBox(width: itemWidth, child: StatCard(
                      label: 'Môn học', value: '${_ctrl.tongMonHoc}',
                      icon: Icons.menu_book_outlined, color: AppColors.xanhDam, bgColor: const Color(0xFFF1F5F9),
                    )),
                    SizedBox(width: itemWidth, child: StatCard(
                      label: 'Đề thi', value: '${_ctrl.tongDeThi}',
                      icon: Icons.assignment_outlined, color: AppColors.xanhLa, bgColor: AppColors.xanhLaNhat,
                    )),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),

            // Latest Users Table
            _buildTableSection(
              title: 'Người dùng mới nhất',
              icon: Icons.people_outlined,
              onAction: () => setState(() => _selectedIndex = 1),
              headers: const ['TÊN', 'EMAIL', 'VAI TRÒ'],
              flexes: const [3, 4, 2],
              rows: latestUsers.map((user) => [
                user.name,
                user.email,
                _roleBadge(user.role),
              ]).toList(),
              emptyText: 'Không có dữ liệu',
            ),
            
            const SizedBox(height: 28),

            _buildTableSection(
              title: 'Môn học',
              icon: Icons.menu_book_outlined,
              onAction: () => setState(() => _selectedIndex = 2),
              headers: const ['TÊN MÔN', 'SỐ CÂU HỎI', 'TRẠNG THÁI'],
              flexes: const [3, 2, 2],
              rows: _ctrl.subjectList.map((subject) => [
                subject.ten,
                '${subject.soCauHoi}',
                AppBadge(
                  label: subject.hoatDong == 1 ? 'Hoạt động' : 'Tạm dừng',
                  color: subject.hoatDong == 1 ? AppColors.xanhLa : AppColors.chuNhat,
                  bgColor: subject.hoatDong == 1 ? AppColors.xanhLaNhat : AppColors.vien2,
                ),
              ]).toList(),
              emptyText: 'Chưa có môn học',
            ),
          ]),
        );
      },
    );
  }

  Widget _buildTableSection({
    required String title,
    required IconData icon,
    VoidCallback? onAction,
    required List<String> headers,
    required List<int> flexes,
    required List<List<dynamic>> rows,
    required String emptyText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.vien.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
          child: SectionHeader(
            title: title,
            icon: icon,
            actionLabel: onAction != null ? 'Xem tất cả →' : null,
            onAction: onAction,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.vien2,
            border: Border(top: BorderSide(color: AppColors.vien), bottom: BorderSide(color: AppColors.vien)),
          ),
          child: Row(
            children: List.generate(headers.length, (i) => Expanded(
              flex: flexes[i],
              child: Text(headers[i], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.chuPhu, letterSpacing: 0.5)),
            )),
          ),
        ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(child: Text(emptyText, style: const TextStyle(color: AppColors.chuNhat))),
          )
        else
          ...rows.asMap().entries.map((entry) {
            final i = entry.key;
            final rowData = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                border: i < rows.length - 1 ? const Border(bottom: BorderSide(color: AppColors.vien2)) : null,
              ),
              child: Row(
                children: List.generate(rowData.length, (index) => Expanded(
                  flex: flexes[index],
                  child: rowData[index] is Widget 
                    ? Align(alignment: Alignment.centerLeft, child: rowData[index])
                    : Text(
                        rowData[index].toString(),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.chu),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                )),
              ),
            );
          }),
      ]),
    );
  }

  Widget _roleBadge(String role) {
    switch (role) {
      case 'admin':   return const AppBadge(label: 'Admin',      color: Color(0xFFB45309), bgColor: Color(0xFFFFFBEB));
      case 'teacher': return const AppBadge(label: 'Giáo viên',  color: AppColors.tim,     bgColor: AppColors.timNhat);
      default:        return const AppBadge(label: 'Học sinh',   color: AppColors.xanhChinh, bgColor: AppColors.xanhNhat);
    }
  }
}
