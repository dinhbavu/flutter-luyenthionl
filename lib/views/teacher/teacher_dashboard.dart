// ============================================================
// LAYER: View – GUI (Giáo viên – Dashboard)
// FILE:  lib/views/teacher/teacher_dashboard.dart
// ============================================================

import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/teacher_controller.dart';
import '../shared/app_sidebar.dart';
import '../shared/app_widgets.dart';
import '../shared/profile_screen.dart';
import '../shared/ai_assistant_widget.dart';
import 'teacher_classrooms_screen.dart';
import 'teacher_exams_screen.dart';
import 'teacher_questions_screen.dart';
import 'teacher_classroom_detail_screen.dart';
import 'teacher_exam_detail_screen.dart';
import 'teacher_subjects_screen.dart';
import 'teacher_classroom_form_screen.dart';
import 'teacher_exam_form_screen.dart';
import 'teacher_question_form_screen.dart';
import '../../models/classroom_model.dart';
import '../../services/auth_service.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});
  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  int _selectedIndex = 0;
  final _ctrl = TeacherController();

  // State for inline forms
  bool _showClassroomForm = false;
  bool _showExamForm = false;
  bool _showQuestionForm = false;

  ClassroomModel? _selectedClassroom; // for editing
  // Note: we can expand this for exams/questions if needed, 
  // currently we'll focus on getting the "New" flow right first as requested.

  final _sidebarItems = const [
    SidebarItem(icon: Icons.dashboard_outlined,   label: 'Tổng quan',    index: 0),
    SidebarItem(icon: Icons.book_outlined,        label: 'Môn học',      index: 1),
    SidebarItem(icon: Icons.school_outlined,      label: 'Lớp học',      index: 2),
    SidebarItem(icon: Icons.description_outlined, label: 'Đề thi',       index: 3),
    SidebarItem(icon: Icons.help_outline,         label: 'Câu hỏi',      index: 4),
    SidebarItem(icon: Icons.person_outline,       label: 'Hồ sơ cá nhân', index: 5),
  ];

  @override
  void initState() { super.initState(); _ctrl.loadDashboard(); }

  Widget _currentPage() {
    if (_showClassroomForm) {
      return TeacherClassroomFormScreen(
        controller: _ctrl,
        classroom: _selectedClassroom,
        onBack: () => setState(() { 
          _showClassroomForm = false; 
          _selectedClassroom = null;
        }),
      );
    }
    if (_showExamForm) {
      return TeacherExamFormScreen(
        controller: _ctrl,
        onBack: () => setState(() => _showExamForm = false),
      );
    }
    if (_showQuestionForm) {
      return TeacherQuestionFormScreen(
        onBack: () => setState(() => _showQuestionForm = false),
      );
    }

    switch (_selectedIndex) {
      case 1: return TeacherSubjectsScreen(controller: _ctrl);
      case 2: return TeacherClassroomsScreen(
        controller: _ctrl,
        onShowForm: (classroom) => setState(() {
          _selectedClassroom = classroom;
          _showClassroomForm = true;
        }),
      );
      case 3: return TeacherExamsScreen(
        controller: _ctrl,
        onShowForm: () => setState(() => _showExamForm = true),
      );
      case 4: return TeacherQuestionsScreen(
        onShowForm: () => setState(() => _showQuestionForm = true),
      );
      case 5: return const ProfileScreen();
      default: return _buildDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 720;
    return Scaffold(
      backgroundColor: AppColors.nen,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E293B), size: 28),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF3B82F6).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: const Icon(Icons.school_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                children: [
                  TextSpan(text: 'Luyện Thi '),
                  TextSpan(text: 'Online', style: TextStyle(color: Color(0xFF3B82F6))),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFF3B82F6),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  AuthService.currentUser?.initials ?? 'V',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: isWide ? null : Drawer(child: AppSidebar(
        currentIndex: _selectedIndex, items: _sidebarItems,
        onItemSelected: (i) { setState(() => _selectedIndex = i); Navigator.pop(context); },
      )),
      body: Stack(
        children: [
          Row(children: [
            if (isWide) AppSidebar(
              currentIndex: _selectedIndex, items: _sidebarItems,
              onItemSelected: (i) => setState(() => _selectedIndex = i),
            ),
            Expanded(child: _currentPage()),
          ]),
          const AiAssistantWidget(),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (_, __) {
        if (_ctrl.loading) return const Center(child: CircularProgressIndicator(color: AppColors.tim));
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // Banner giáo viên (tím)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFA78BFA)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF7C3AED).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Xin chào, ${AuthService.currentUser?.name ?? 'Giáo Viên'}! 👩‍🏫',
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Quản lý lớp học, đề thi và theo dõi kết quả học sinh.',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85)),
                  ),
                  const SizedBox(height: 20),
                  // Buttons stack
                  _fullWidthBannerBtn(Icons.add, 'Tạo lớp học', () => setState(() => _showClassroomForm = true)),
                  const SizedBox(height: 10),
                  _fullWidthBannerBtn(Icons.add, 'Tạo đề thi', () => setState(() => _showExamForm = true)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stats
            // Stats 2x2 Grid
            GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width < 500 ? 1 : 2,
                crossAxisSpacing: 12, mainAxisSpacing: 12,
                mainAxisExtent: 100,
              ),

              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStatCard('Lớp học', '${_ctrl.soLopHoc}', Icons.domain_rounded, const Color(0xFF2563EB)),
                _buildStatCard('Câu hỏi đã tạo', '${_ctrl.soCauHoi}', Icons.help_center_rounded, const Color(0xFF7C3AED)),
                _buildStatCard('Đề thi đã tạo', '${_ctrl.soDeThis}', Icons.description_rounded, const Color(0xFFEA580C)),
                _buildStatCard('Điểm TB học sinh', '0.0', Icons.auto_graph_rounded, const Color(0xFF0D9488)),
              ],
            ),
            const SizedBox(height: 24),

            // Lớp học
            SectionHeader(
              title: 'Lớp học của tôi',
              icon: Icons.apartment_rounded,
              actionLabel: 'Xem tất cả →',
              onAction: () => setState(() => _selectedIndex = 2),
            ),
            const SizedBox(height: 12),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.vien),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _ctrl.lopHocList.length,
                    itemBuilder: (context, index) {
                      final lop = _ctrl.lopHocList[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.nenTrang,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.vien),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => TeacherClassroomDetailScreen(classroom: lop, controller: _ctrl)));
                          },
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.timNhat.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.apartment_rounded, color: AppColors.tim, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(lop.tenLop, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.chu)),
                                        const Spacer(),
                                        const Icon(Icons.circle, color: AppColors.xanhLa, size: 10),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(lop.maLop.split('').join(' '), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.tim, letterSpacing: 1.5)),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.people_alt_outlined, size: 14, color: AppColors.chuPhu),
                                        const SizedBox(width: 4),
                                        Text('${lop.soHocSinh}', style: const TextStyle(fontSize: 12, color: AppColors.chuPhu)),
                                        const SizedBox(width: 16),
                                        const Icon(Icons.description_outlined, size: 14, color: AppColors.chuPhu),
                                        const SizedBox(width: 4),
                                        Text('${lop.soDeThis}', style: const TextStyle(fontSize: 12, color: AppColors.chuPhu)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  
                  // Dashed Add Button
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => setState(() => _showClassroomForm = true),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: AppColors.timNhat.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.tim.withOpacity(0.3), style: BorderStyle.none),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.tim),
                              ),
                              child: const Icon(Icons.add, color: AppColors.tim, size: 18),
                            ),
                            const SizedBox(height: 12),
                            const Text('Tạo lớp mới', style: TextStyle(color: AppColors.tim, fontWeight: FontWeight.w600, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Đề thi gần đây
            SectionHeader(
              title: 'Đề thi của tôi',
              icon: Icons.description_rounded,
              actionLabel: 'Xem tất cả →',
              onAction: () => setState(() => _selectedIndex = 3),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.vien),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
                    ),
                    child: const Row(
                      children: [
                        Expanded(flex: 3, child: Text('TÊN ĐỀ THI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.chuPhu))),
                        Expanded(flex: 2, child: Text('MÔN HỌC', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.chuPhu))),
                        Expanded(flex: 2, child: Text('TRẠNG THÁI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.chuPhu), textAlign: TextAlign.center)),
                        Expanded(flex: 2, child: Text('LƯỢT THI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.chuPhu), textAlign: TextAlign.center)),
                      ],
                    ),
                  ),
                  if (_ctrl.examList.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: Text('Chưa có đề thi nào', style: TextStyle(color: AppColors.chuPhu))),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: _ctrl.examList.length > 5 ? 5 : _ctrl.examList.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.vien),
                      itemBuilder: (context, index) {
                        final e = _ctrl.examList[index];
                        return InkWell(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeacherExamDetailScreen(exam: e))),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Expanded(flex: 3, child: Text(e.tieuDe, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.chu))),
                                Expanded(flex: 2, child: Text(e.monHoc ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.chuPhu))),
                                Expanded(flex: 2, child: Center(
                                  child: AppBadge(
                                    label: e.trangThai == '1' ? 'Mở' : 'Đóng',
                                    color: e.trangThai == '1' ? AppColors.xanhLa : AppColors.cam,
                                    bgColor: e.trangThai == '1' ? AppColors.xanhLaNhat : AppColors.camNhat,
                                  ),
                                )),
                                const Expanded(flex: 2, child: Text('-', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.chuPhu))),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ]),
        );
      },
    );
  }

  Widget _fullWidthBannerBtn(IconData icon, String label, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: Colors.white),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.vien),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.015), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: primaryColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(title, style: const TextStyle(fontSize: 11, color: AppColors.chuPhu, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: primaryColor, letterSpacing: -0.5)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
