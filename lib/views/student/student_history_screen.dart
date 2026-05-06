// ============================================================
// LAYER: View – GUI (Học sinh – Lịch sử thi)
// FILE:  lib/views/student/student_history_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_theme.dart';
import '../../controllers/student_controller.dart';
import '../shared/app_widgets.dart';

class StudentHistoryScreen extends StatefulWidget {
  const StudentHistoryScreen({super.key});
  @override
  State<StudentHistoryScreen> createState() => _StudentHistoryScreenState();
}

class _StudentHistoryScreenState extends State<StudentHistoryScreen> {
  final _ctrl = StudentController();
  String _selectedSubject = 'Tất cả môn';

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
              decoration: BoxDecoration(color: AppColors.camNhat, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.history_rounded, color: AppColors.cam, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Lịch sử thi', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.chu, letterSpacing: -0.5)),
                Text('Tất cả các lần thi của bạn', style: TextStyle(fontSize: 13, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
              ]),
            ),
          ]),
          const SizedBox(height: 24),

          // Filter
          _buildFilter(),
          const SizedBox(height: 20),

          // Table-like View
          ListenableBuilder(
            listenable: _ctrl,
            builder: (context, _) {
              if (_ctrl.loading) {
                return const Center(child: Padding(padding: EdgeInsets.all(60), child: CircularProgressIndicator(color: AppColors.xanhChinh)));
              }

              final filtered = _ctrl.historyList.where((h) {
                return _selectedSubject == 'Tất cả môn' || h.tenDeThi?.contains(_selectedSubject) == true; // Note: simplified logic as monHoc isn't directly in history model, might need improvement
              }).toList();

              return Container(
                decoration: BoxDecoration(
                  color: AppColors.nenTrang,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.vien.withOpacity(0.5)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))
                  ],
                ),
                child: Column(children: [
                  // Table Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: const Row(children: [
                      Expanded(flex: 3, child: Text('ĐỀ THI', style: _headerStyle)),
                      Expanded(flex: 2, child: Text('ĐIỂM SỐ', style: _headerStyle)),
                      Expanded(flex: 2, child: Text('CÂU ĐÚNG', style: _headerStyle)),
                      Expanded(flex: 2, child: Text('THỜI GIAN', style: _headerStyle)),
                    ]),
                  ),

                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(40),
                      child: EmptyStateWidget(
                        title: 'Chưa có lịch sử thi',
                        subtitle: 'Các bài thi bạn đã tham gia sẽ xuất hiện tại đây.',
                        icon: Icons.history_edu_rounded,
                      ),
                    )
                  else
                    ...filtered.asMap().entries.map((entry) {
                      final i = entry.key;
                      final h = entry.value;
                      final bool dat = h.trangThai == 'da_nop' && h.tongCau > 0 && (h.soCauDung / h.tongCau >= 0.5);
                      
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          border: i < filtered.length - 1 ? const Border(bottom: BorderSide(color: Color(0xFFF1F5F9))) : null,
                        ),
                        child: InkWell(
                          onTap: () {}, // Detail view if needed
                          child: Row(children: [
                            // Exam Name
                            Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(h.tenDeThi ?? 'Không rõ', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.chu)),
                              const SizedBox(height: 4),
                              Text(h.nopLuc != null ? DateFormat('dd/MM/yy HH:mm').format(h.nopLuc!) : 'Chưa nộp', style: const TextStyle(fontSize: 11, color: AppColors.chuPhu)),
                            ])),
                            
                            // Score
                            Expanded(flex: 2, child: Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: dat ? AppColors.xanhLaNhat : AppColors.doNhat,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(h.diemSo.toStringAsFixed(1), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: dat ? AppColors.xanhLa : AppColors.doMau)),
                              ),
                            ])),

                            // Correct Questions
                            Expanded(flex: 2, child: Text('${h.soCauDung}/${h.tongCau}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chuPhu))),

                            // Time spent
                            Expanded(flex: 2, child: Text('${(h.thoiGianLam / 60).floor()}:${(h.thoiGianLam % 60).toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chuPhu))),
                          ]),
                        ),
                      );
                    }).toList(),
                ]),
              );
            },
          ),
        ]),
      ),
    );
  }

  static const _headerStyle = TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF94A3B8), letterSpacing: 1);

  Widget _buildFilter() {
    final subjects = {'Tất cả môn', ..._ctrl.examList.map((e) => e.monHoc ?? 'Khác')};
    
    return Container(
      width: 180,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.vien),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedSubject,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chu),
          items: subjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _selectedSubject = v!),
        ),
      ),
    );
  }
}
