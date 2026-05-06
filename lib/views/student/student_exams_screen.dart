// ============================================================
// LAYER: View – GUI (Học sinh – Đề thi)
// FILE:  lib/views/student/student_exams_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/student_controller.dart';
import '../shared/app_widgets.dart';
import 'exam_info_screen.dart';

class StudentExamsScreen extends StatefulWidget {
  const StudentExamsScreen({super.key});
  @override
  State<StudentExamsScreen> createState() => _StudentExamsScreenState();
}

class _StudentExamsScreenState extends State<StudentExamsScreen> {
  final _ctrl = StudentController();
  final _searchCtrl = TextEditingController();
  String _selectedSubject = 'Tất cả môn học';

  @override
  void initState() {
    super.initState();
    _ctrl.loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.xanhNhat, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.edit_document, color: AppColors.xanhChinh, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Làm bài thi', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.chu, letterSpacing: -0.5)),
                Text('Chọn đề thi để bắt đầu luyện tập', style: TextStyle(fontSize: 13, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
              ]),
            ),
          ]),
          const SizedBox(height: 24),

          // Search Card
          _buildSearchCard(),
          const SizedBox(height: 32),

          const Text('Đề thi gợi ý', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu)),
          const SizedBox(height: 16),

          ListenableBuilder(
            listenable: _ctrl,
            builder: (_, __) {
              if (_ctrl.loading) return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: AppColors.xanhChinh)));
              
              // Local filtering
              final filtered = _ctrl.examList.where((e) {
                final matchSearch = e.tieuDe.toLowerCase().contains(_searchCtrl.text.toLowerCase());
                final matchSub = _selectedSubject == 'Tất cả môn học' || e.monHoc == _selectedSubject;
                return matchSearch && matchSub;
              }).toList();

              if (filtered.isEmpty) {
                return const EmptyStateWidget(
                  title: 'Chưa có đề thi nào',
                  subtitle: 'Các đề thi phù hợp với tiêu chí tìm kiếm sẽ xuất hiện tại đây.',
                  icon: Icons.assignment_late_outlined,
                );
              }

              return Column(
                children: filtered.map((e) => ExamCard(
                  title: e.tieuDe,
                  soCau: e.soCauHoi,
                  thoiGian: e.thoiGian,
                  monHoc: e.monHoc,
                  actionLabel: 'Vào thi',
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ExamInfoScreen(exam: e)));
                  },
                )).toList(),
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _buildSearchCard() {
    // Collect all subjects from examList
    final subjects = {'Tất cả môn học', ..._ctrl.examList.map((e) => e.monHoc ?? 'Khác')};

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.vien.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          // Search Field
          Expanded(
            flex: 3,
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm đề thi...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.chuPhu, size: 20),
                filled: true, fillColor: AppColors.nen,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.xanhChinh, width: 1.5)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Subject Filter
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.nen,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.xanhChinh.withOpacity(0.3), width: 1.5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: subjects.contains(_selectedSubject) ? _selectedSubject : 'Tất cả môn học',
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.xanhChinh),
                  style: const TextStyle(fontSize: 13, color: AppColors.chu, fontWeight: FontWeight.w600),
                  items: subjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (val) => setState(() => _selectedSubject = val!),
                ),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        // Search button
        SizedBox(
          width: 100,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.search_rounded, size: 18),
            label: const Text('Tìm'),
            onPressed: () => setState(() {}),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: AppColors.xanhChinh,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
          ),
        ),
      ]),
    );
  }
}
