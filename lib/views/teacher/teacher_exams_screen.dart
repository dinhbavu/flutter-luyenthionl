import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/teacher_controller.dart';
import '../../models/exam_model.dart';
import '../shared/app_widgets.dart';
import 'teacher_exam_detail_screen.dart';
import 'teacher_exam_form_screen.dart';

class TeacherExamsScreen extends StatefulWidget {
  final TeacherController controller;
  final VoidCallback onShowForm;
  const TeacherExamsScreen({super.key, required this.controller, required this.onShowForm});
  @override
  State<TeacherExamsScreen> createState() => _TeacherExamsScreenState();
}

class _TeacherExamsScreenState extends State<TeacherExamsScreen> {
  final _searchCtrl = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    widget.controller.loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final exams = widget.controller.examList;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Đề thi của tôi',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.chu),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Quản lý và theo dõi đề thi',
                        style: TextStyle(fontSize: 13, color: AppColors.chuPhu),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: widget.onShowForm,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Tạo đề thi mới'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.xanhChinh,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Search & Filter Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.nenTrang,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.vien),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _searchCtrl,
                            decoration: InputDecoration(
                              hintText: 'Tìm đề thi...',
                              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.chuNhat),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.vien)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.vien)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.vien),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: 'Tất cả',
                                items: ['Tất cả', 'Đang mở', 'Đã đóng', 'Nháp'].map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
                                onChanged: (v) {},
                                icon: const Icon(Icons.keyboard_arrow_down, size: 20, color: AppColors.chuNhat),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.search, size: 16),
                        label: const Text('Tìm'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.xanhChinh,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Table Content
              Container(
                decoration: BoxDecoration(
                  color: AppColors.nenTrang,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.vien),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: 1260, // Total width for all columns
                    child: Column(
                      children: [
                        // Table Header
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.05),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          child: Row(
                            children: [
                              _headerCell('TÊN ĐỀ THI', 200),
                              _headerCell('MÔN HỌC', 130),
                              _headerCell('LOẠI & CẤU HÌNH', 150),
                              _headerCell('KHÓ / TB / DỄ', 140),
                              _headerCell('ĐIỂM ĐẠT', 90),
                              _headerCell('MAX LẦN THI', 100),
                              _headerCell('THỜI HẠN', 180),
                              _headerCell('LƯỢT THI', 70),
                              _headerCell('ĐIỂM TB', 70),
                              _headerCell('TRẠNG THÁI', 80),
                            ],
                          ),
                        ),
                        
                        // Table Body
                        if (widget.controller.loading && exams.isEmpty)
                          const Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: AppColors.xanhChinh))
                        else if (exams.isEmpty)
                          _buildEmptyState(context)
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: exams.length,
                            separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.vien),
                            itemBuilder: (context, index) => _buildExamRow(exams[index]),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _headerCell(String text, double width) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.chuPhu, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildExamRow(ExamModel exam) {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => TeacherExamDetailScreen(exam: exam)));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            // TÊN ĐỀ
            SizedBox(
              width: 200,
              child: Text(
                exam.tieuDe,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.chu),
              ),
            ),
            // MÔN HỌC
            SizedBox(
              width: 130,
              child: Text(
                exam.monHoc ?? '---',
                style: const TextStyle(fontSize: 12, color: AppColors.chuPhu),
              ),
            ),
            // LOẠI & CẤU HÌNH
            SizedBox(
              width: 150,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(exam.loai == 'ngau_nhien' ? Icons.shuffle : Icons.list_alt, size: 12, color: AppColors.xanhChinh),
                      const SizedBox(width: 4),
                      Text(exam.loai == 'ngau_nhien' ? 'Ngẫu nhiên' : 'Tự chọn', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${exam.soCauHoi} câu / ${exam.thoiGian}\'', style: const TextStyle(fontSize: 11, color: AppColors.chuPhu)),
                ],
              ),
            ),
            // KHÓ / TB / DỄ
            SizedBox(
              width: 140,
              child: Row(
                children: [
                  _difficultyBadge(exam.soCauKho, Colors.red),
                  const Text(' / ', style: TextStyle(fontSize: 10, color: AppColors.chuNhat)),
                  _difficultyBadge(exam.soCauTB, AppColors.cam),
                  const Text(' / ', style: TextStyle(fontSize: 10, color: AppColors.chuNhat)),
                  _difficultyBadge(exam.soCauDe, AppColors.xanhLa),
                ],
              ),
            ),
            // ĐIỂM ĐẠT
            SizedBox(
              width: 90,
              child: Text(
                '${exam.diemDat}%',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.tim),
              ),
            ),
            // MAX LẦN THI
            SizedBox(
              width: 100,
              child: Text(
                exam.soLanThi == 0 ? 'Không giới hạn' : '${exam.soLanThi} lần',
                style: const TextStyle(fontSize: 11, color: AppColors.chuPhu),
              ),
            ),
            // THỜI HẠN
            SizedBox(
              width: 180,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _dateText('Mở:', exam.moLuc),
                  const SizedBox(height: 2),
                  _dateText('Đóng:', exam.dongLuc),
                ],
              ),
            ),
            // LƯỢT THI
            SizedBox(
              width: 70,
              child: Text(
                '${exam.soLuotThi}',
                style: const TextStyle(fontSize: 12, color: AppColors.xanhLa, fontWeight: FontWeight.w700),
              ),
            ),
            // ĐIỂM TB
            SizedBox(
              width: 70,
              child: Text(
                exam.diemTB.toStringAsFixed(1),
                style: const TextStyle(fontSize: 12, color: AppColors.tim, fontWeight: FontWeight.w700),
              ),
            ),
            // TRẠNG THÁI
            SizedBox(
              width: 80,
              child: AppBadge(
                label: exam.daMo ? 'Mở' : (exam.trangThai == 'nhap' ? 'Nháp' : 'Đóng'),
                color: exam.daMo ? AppColors.xanhLa : (exam.trangThai == 'nhap' ? AppColors.cam : AppColors.doMau),
                bgColor: exam.daMo ? AppColors.xanhLaNhat : (exam.trangThai == 'nhap' ? AppColors.camNhat : AppColors.doMau.withOpacity(0.1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _difficultyBadge(int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text('$count', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget _dateText(String label, String? isoDate) {
    if (isoDate == null) return Text('$label ---', style: const TextStyle(fontSize: 10, color: AppColors.chuPhu));
    final date = DateTime.tryParse(isoDate);
    if (date == null) return Text('$label ---', style: const TextStyle(fontSize: 10, color: AppColors.chuPhu));
    
    // Simple format: dd/MM HH:mm
    final f = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return Text('$label $f', style: const TextStyle(fontSize: 10, color: AppColors.chu, fontWeight: FontWeight.w500));
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 40),
      child: Column(
        children: [
          Icon(Icons.description_outlined, size: 80, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 24),
          const Text(
            'Chưa có đề thi nào',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.chuPhu),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: widget.onShowForm,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Tạo đề thi đầu tiên'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.xanhChinh,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToForm(BuildContext context) {
    widget.onShowForm();
  }
}
