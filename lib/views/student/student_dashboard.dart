// ============================================================
// LAYER: View – GUI (Học sinh)
// FILE:  lib/views/student/student_dashboard.dart
// Màn hình chính của Học sinh – layout sidebar + content
// ============================================================

import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/student_controller.dart';
import '../shared/app_sidebar.dart';
import '../shared/app_widgets.dart';
import '../shared/profile_screen.dart';
import 'student_classrooms_screen.dart';
import 'student_exams_screen.dart';
import 'student_leaderboard_screen.dart';
import 'student_history_screen.dart';
import 'exam_info_screen.dart';
import '../../services/auth_service.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _selectedIndex = 0;
  final _controller  = StudentController();

  final _sidebarItems = const [
    SidebarItem(icon: Icons.dashboard_outlined,    label: 'Tổng quan',   index: 0),
    SidebarItem(icon: Icons.school_outlined,       label: 'Lớp học',     index: 1),
    SidebarItem(icon: Icons.description_outlined,  label: 'Đề thi',      index: 2),
    SidebarItem(icon: Icons.history,               label: 'Lịch sử thi', index: 3),
    SidebarItem(icon: Icons.leaderboard_outlined,  label: 'Bảng xếp hạng', index: 4),
    SidebarItem(icon: Icons.person_outline,        label: 'Hồ sơ cá nhân', index: 5),
  ];

  @override
  void initState() {
    super.initState();
    _controller.loadDashboard();
    _controller.loadLeaderboard();
  }

  Widget _currentPage() {
    switch (_selectedIndex) {
      case 1: return const StudentClassroomsScreen();
      case 2: return const StudentExamsScreen();
      case 3: return const StudentHistoryScreen();
      case 4: return const StudentLeaderboardScreen();
      case 5: return const ProfileScreen();
      default: return _buildDashboardContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 720;
    return Scaffold(
      backgroundColor: AppColors.nen,
      appBar: isWide ? null : _buildMobileAppBar(),
      drawer: isWide ? null : Drawer(child: AppSidebar(
        currentIndex: _selectedIndex,
        items: _sidebarItems,
        onItemSelected: (i) { setState(() => _selectedIndex = i); Navigator.pop(context); },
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

  AppBar _buildMobileAppBar() => AppBar(
    title: const Text('LuyenThiOnl'),
    backgroundColor: AppColors.nenTrang,
    foregroundColor: AppColors.chu,
    elevation: 0,
    bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: AppColors.vien, height: 1)),
  );

  Widget _buildDashboardContent() {
    return ListenableBuilder(
      listenable: _controller,
      builder: (_, __) {
        // if (_controller.loading) return const Center(child: CircularProgressIndicator(color: AppColors.xanhChinh));
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ---- Banner ----
            _buildBanner(),
            const SizedBox(height: 20),

            // ---- Stats ----
            GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width > 900 ? 4 : (MediaQuery.of(context).size.width < 500 ? 1 : 2),
                crossAxisSpacing: 12, mainAxisSpacing: 12,
                mainAxisExtent: 100,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                StatCard(label: 'Tổng lượt thi',    value: '${_controller.tongLuotThi}',   icon: Icons.edit_note,           color: AppColors.xanhChinh,  bgColor: AppColors.xanhNhat),
                StatCard(label: 'Lượt đạt yêu cầu', value: '${_controller.tongDat}',       icon: Icons.check_circle_outline, color: AppColors.xanhLa,     bgColor: AppColors.xanhLaNhat),
                StatCard(label: 'Điểm trung bình',  value: _controller.diemTrungBinh.toStringAsFixed(1), icon: Icons.star_outline, color: AppColors.cam, bgColor: AppColors.camNhat),
                StatCard(label: 'Lớp đang học',     value: '${_controller.soLopHoc}',      icon: Icons.school_outlined,     color: AppColors.tim,        bgColor: AppColors.timNhat),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Lớp học đang tham gia',
              icon: Icons.school_rounded,
              actionLabel: 'Xem tất cả →',
              onAction: () => setState(() => _selectedIndex = 1),
            ),
            const SizedBox(height: 16),
            if (_controller.lopHocList.isEmpty)
              EmptyStateWidget(
                title: 'Chưa tham gia lớp học nào',
                subtitle: 'Hãy nhập mã lớp từ giáo viên để bắt đầu hành trình học tập nhé!',
                icon: Icons.school_outlined,
                buttonLabel: 'Tham gia lớp ngay',
                onButtonPressed: () => setState(() => _selectedIndex = 1),
              )
            else
              GridView(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.of(context).size.width > 900 ? 3 : (MediaQuery.of(context).size.width < 600 ? 1 : 2),
                  crossAxisSpacing: 16, mainAxisSpacing: 16,
                  mainAxisExtent: 200,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: _controller.lopHocList.map((lop) => ClassroomCard(
                  tenLop: lop.tenLop,
                  giaoVien: lop.giaoVienName,
                  soHocSinh: lop.soHocSinh,
                  soDeThis: lop.soDeThis,
                  accentColor: AppColors.xanhChinh,
                  onTap: () => setState(() => _selectedIndex = 1),
                )).toList(),
              ),
            const SizedBox(height: 32),

            // ---- Đề thi mới nhất ----
            SectionHeader(
              title: 'Đề thi từ lớp học',
              icon: Icons.assignment_outlined,
              actionLabel: 'Xem tất cả →',
              onAction: () => setState(() => _selectedIndex = 2),
            ),
            const SizedBox(height: 16),
            if (_controller.examList.isEmpty)
              const EmptyStateWidget(
                title: 'Chưa có đề thi nào',
                subtitle: 'Các đề thi từ lớp học của bạn sẽ xuất hiện tại đây.',
                icon: Icons.assignment_late_outlined,
              )
            else
              ..._controller.examList.map((e) => ExamCard(
                title: e.tieuDe,
                soCau: e.soCauHoi,
                thoiGian: e.thoiGian,
                monHoc: e.monHoc,
                actionLabel: 'Vào thi',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ExamInfoScreen(exam: e)));
                },
              )),
            const SizedBox(height: 32),

            // ---- Lịch sử thi ----
            SectionHeader(
              title: 'Lịch sử gần đây',
              icon: Icons.history_rounded,
              actionLabel: 'Xem tất cả →',
              onAction: () => setState(() => _selectedIndex = 3),
            ),
            const SizedBox(height: 16),
            if (_controller.historyList.isEmpty)
              const EmptyStateWidget(
                title: 'Chưa có lịch sử thi',
                subtitle: 'Kết quả các bài thi bạn đã tham gia sẽ được lưu trữ tại đây.',
                icon: Icons.history_edu_rounded,
              )
            else
              ..._controller.historyList.take(5).map((h) {
                final bool dat = h.trangThai == 'da_nop' && h.tongCau > 0 && (h.soCauDung / h.tongCau >= 0.5);
                return HistoryCard(
                  title: h.tenDeThi ?? 'Bài thi không tên',
                  score: h.diemSo,
                  date: h.nopLuc ?? h.batDauLuc ?? DateTime.now(),
                  isPass: dat,
                  onTap: () => setState(() => _selectedIndex = 3),
                );
              }),
            const SizedBox(height: 32),
          ]),
        ),
      );
      },
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6), Color(0xFF60A5FA)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: AppColors.xanhChinh.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(children: [
          // Background decoration
          Positioned(
            right: -20, bottom: -20,
            child: Icon(Icons.school_rounded, size: 250, color: Colors.white.withOpacity(0.1)),
          ),
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(children: [
                  Expanded(
                    child: Text('Xin chào, ${AuthService.currentUser?.name ?? 'Bạn'}!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
                  ),
                  const SizedBox(width: 8),
                  const Text('👋', style: TextStyle(fontSize: 24)),
                ]),
                const SizedBox(height: 8),
                Text('Khám phá những thử thách mới và nâng cao kiến thức ngay thôi.',
                  style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.w500)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _bannerBtn(Icons.auto_awesome_mosaic_rounded, 'Lớp của tôi', () => setState(() => _selectedIndex = 1)),
                    _bannerBtn(Icons.edit_calendar_rounded, 'Làm bài thi', () => setState(() => _selectedIndex = 2)),
                  ],
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _bannerBtn(IconData icon, String label, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}
