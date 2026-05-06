import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_theme.dart';
import '../../controllers/teacher_controller.dart';
import '../../models/classroom_model.dart';
import '../../services/classroom_service.dart';
import '../shared/app_widgets.dart';
import 'teacher_classroom_form_screen.dart';

class TeacherClassroomDetailScreen extends StatefulWidget {
  final ClassroomModel classroom;
  final TeacherController controller;

  const TeacherClassroomDetailScreen({
    super.key, 
    required this.classroom, 
    required this.controller,
  });

  @override
  State<TeacherClassroomDetailScreen> createState() => _TeacherClassroomDetailScreenState();
}

class _TeacherClassroomDetailScreenState extends State<TeacherClassroomDetailScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _exams = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final sts = await ClassroomService.getStudentsInClassroom(widget.classroom.id);
      final exs = await ClassroomService.getExamsInClassroom(widget.classroom.id);
      if (mounted) {
        setState(() {
          _students = sts;
          _exams = exs;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('Error: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _removeStudent(int studentId) async {
    await ClassroomService.removeStudentFromClassroom(widget.classroom.id, studentId);
    _loadData();
  }

  Future<void> _removeExam(int examId) async {
    await ClassroomService.removeExamFromClassroom(widget.classroom.id, examId);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.nen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.chu,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header (Title & Breadcrumb)
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.timNhat.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.apartment_rounded, color: AppColors.tim, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.classroom.tenLop,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.chu, letterSpacing: -0.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Lớp học / ${widget.classroom.tenLop}',
              style: const TextStyle(fontSize: 13, color: AppColors.chuPhu),
            ),
            const SizedBox(height: 20),

            // 2. Action Buttons
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TeacherClassroomFormScreen(
                          controller: widget.controller,
                          classroom: widget.classroom,
                          onBack: () {
                            Navigator.pop(context);
                            _loadData();
                          },
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Chỉnh sửa'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.chuPhu,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.vien),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _loadData,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Làm mới'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.chuPhu,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.vien),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Gradient Class Code Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF6B21A8), Color(0xFF9333EA), Color(0xFFA855F7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF9333EA).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MÃ THAM GIA LỚP',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white.withOpacity(0.8), letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.classroom.maLop.split('').join('  '),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chia sẻ mã này cho học sinh để họ tham gia lớp học',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85)),
                  ),
                  const SizedBox(height: 20),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: widget.classroom.maLop));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã sao chép mã tham gia lớp!')));
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.copy_rounded, size: 16, color: Colors.white),
                            SizedBox(width: 8),
                            Text('Sao chép', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (_loading)
              const Center(child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ))
            else ...[
              // 4. Students Section
              _buildStudentsSection(),
              const SizedBox(height: 20),

              // 5. Exams Section
              _buildExamsSection(),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.vien),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.people_alt_rounded, size: 20, color: AppColors.xanhChinh),
                const SizedBox(width: 10),
                Text(
                  'Học sinh (${_students.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.chu),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.vien),
          if (_students.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off_outlined, size: 40, color: AppColors.chuNhat.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text(
                    'Chưa có học sinh tham gia',
                    style: TextStyle(color: AppColors.chuPhu, fontSize: 14),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _students.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 60),
              itemBuilder: (context, i) {
                final st = _students[i]['nguoi_dung'];
                final joinDate = DateTime.parse(_students[i]['tham_gia_luc']);
                return ListTile(
                  leading: AvatarWidget(initials: (st['ho_ten'] ?? 'U').substring(0, 1), size: 40),
                  title: Text(st['ho_ten'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(st['email'] ?? '', style: const TextStyle(fontSize: 12, color: AppColors.chuPhu)),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: AppColors.doMau),
                    tooltip: 'Xóa học sinh',
                    onPressed: () => _removeStudent(st['id']),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildExamsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.vien),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.description_rounded, size: 20, color: AppColors.tim),
                const SizedBox(width: 10),
                Text(
                  'Đề thi trong lớp (${_exams.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.chu),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _showAssignExamDialog,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Gán đề thi'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.tim),
                )
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.vien),
          if (_exams.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note_add_outlined, size: 40, color: AppColors.chuNhat.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text(
                    'Chưa có đề thi nào trong lớp',
                    style: TextStyle(color: AppColors.chuPhu, fontSize: 14),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _exams.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final ex = _exams[i]['de_thi'];
                return ListTile(
                  title: Text(ex['tieu_de'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('${ex['thoi_gian']} phút - ${ex['so_cau_hoi']} câu', style: const TextStyle(fontSize: 12, color: AppColors.chuPhu)),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, color: AppColors.doMau),
                    tooltip: 'Gỡ đề thi khỏi lớp',
                    onPressed: () => _removeExam(ex['id']),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _showAssignExamDialog() async {
    // Nếu danh sách đề thi trống hoặc chỉ có ít, thử tải lại để đồng bộ
    if (widget.controller.examList.isEmpty) {
      await widget.controller.loadDashboard();
    }

    // Lọc các đề thi chưa được gán vào lớp này bằng cách so sánh ID
    final assignedIds = _exams.map((e) => e['de_thi_id'].toString()).toSet();
    final availableExams = widget.controller.examList
        .where((e) => !assignedIds.contains(e.id.toString()))
        .toList();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.vien, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('Gán đề thi vào lớp', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu)),
            const SizedBox(height: 8),
            Text('Chọn đề thi từ thư viện của bạn', style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
            const SizedBox(height: 20),
            if (availableExams.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.chuNhat.withOpacity(0.5)),
                      const SizedBox(height: 16),
                      Text(
                        widget.controller.examList.isEmpty 
                          ? 'Bạn chưa có đề thi nào trong thư viện' 
                          : 'Tất cả đề thi của bạn đã được gán vào lớp này',
                        style: const TextStyle(color: AppColors.chuPhu),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: availableExams.length,
                  itemBuilder: (context, i) {
                    final ex = availableExams[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.vien),
                      ),
                      child: ListTile(
                        onTap: () async {
                          Navigator.pop(context);
                          await widget.controller.assignExamToClassroom(widget.classroom.id, ex.id);
                          _loadData();
                          if (mounted && widget.controller.error == null) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gán đề thi thành công!')));
                          }
                        },
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.timNhat, borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.assignment_outlined, color: AppColors.tim, size: 20),
                        ),
                        title: Text(ex.tieuDe, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        subtitle: Text('${ex.thoiGian} phút - ${ex.soCauHoi} câu', style: const TextStyle(fontSize: 12)),
                        trailing: const Icon(Icons.add_circle_outline, color: AppColors.tim, size: 20),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
