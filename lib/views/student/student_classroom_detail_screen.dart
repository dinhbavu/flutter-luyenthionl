import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../models/classroom_model.dart';
import '../../models/exam_model.dart';
import '../../services/classroom_service.dart';
import '../../services/auth_service.dart';
import '../shared/app_widgets.dart';
import 'exam_info_screen.dart';

class StudentClassroomDetailScreen extends StatefulWidget {
  final ClassroomModel classroom;

  const StudentClassroomDetailScreen({super.key, required this.classroom});

  @override
  State<StudentClassroomDetailScreen> createState() => _StudentClassroomDetailScreenState();
}

class _StudentClassroomDetailScreenState extends State<StudentClassroomDetailScreen> {
  bool _loading = true;
  List<ExamModel> _exams = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final exsMap = await ClassroomService.getExamsInClassroom(widget.classroom.id);
      final exs = exsMap.map((e) {
        final exMap = e['de_thi'];
        return ExamModel.fromJson(exMap);
      }).toList();

      if (mounted) {
        setState(() {
          _exams = exs;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading classroom exams: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.nen,
      appBar: AppBar(
        title: Text(widget.classroom.tenLop),
        backgroundColor: AppColors.xanhChinh,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Rời khỏi lớp',
            onPressed: () => _confirmLeave(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header info
            Row(
              children: [
                const Icon(Icons.person, color: AppColors.chuPhu, size: 20),
                const SizedBox(width: 8),
                Text('Giáo viên: ${widget.classroom.giaoVienName}', style: const TextStyle(fontSize: 16, color: AppColors.chu)),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Đề thi trong lớp', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu)),
            const SizedBox(height: 16),

            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
            else if (_exams.isEmpty)
              const EmptyStateWidget(
                title: 'Chưa có đề thi',
                subtitle: 'Giáo viên chưa giao bài tập nào cho lớp học này.',
                icon: Icons.assignment_late_outlined,
              )
            else
              Column(
                children: _exams.map((e) => ExamCard(
                  title: e.tieuDe,
                  soCau: e.soCauHoi,
                  thoiGian: e.thoiGian,
                  monHoc: e.monHoc,
                  actionLabel: 'Vào thi',
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ExamInfoScreen(exam: e)));
                  },
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }

  void _confirmLeave(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rời khỏi lớp học'),
        content: Text('Bạn có chắc muốn rời khỏi lớp "${widget.classroom.tenLop}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // close dialog
              final uid = AuthService.currentUser?.id;
              if (uid == null) return;

              try {
                await ClassroomService.removeStudentFromClassroom(widget.classroom.id, uid);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã rời khỏi lớp học.')));
                  Navigator.pop(context); // Quay lại màn hình danh sách lớp
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                }
              }
            },
            child: const Text('Rời lớp', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
