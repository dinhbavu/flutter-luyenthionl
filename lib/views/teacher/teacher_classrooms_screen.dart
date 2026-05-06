import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_theme.dart';
import '../../controllers/teacher_controller.dart';
import '../../models/classroom_model.dart';
import '../shared/app_widgets.dart';
import 'teacher_classroom_detail_screen.dart';
import 'teacher_classroom_form_screen.dart';

class TeacherClassroomsScreen extends StatefulWidget {
  final TeacherController controller;
  final Function(ClassroomModel?) onShowForm;
  const TeacherClassroomsScreen({super.key, required this.controller, required this.onShowForm});
  @override
  State<TeacherClassroomsScreen> createState() => _TeacherClassroomsScreenState();
}

class _TeacherClassroomsScreenState extends State<TeacherClassroomsScreen> {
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
        final classrooms = widget.controller.lopHocList;

        if (widget.controller.loading && classrooms.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: AppColors.tim));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.timNhat,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.apartment_rounded, color: AppColors.tim, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lớp học của tôi',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu),
                        ),
                        Text(
                          'Quản lý lớp học và học sinh',
                          style: TextStyle(fontSize: 13, color: AppColors.chuPhu),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Add Button
              ElevatedButton.icon(
                onPressed: () => widget.onShowForm(null),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tạo lớp mới'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tim,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 24),

              // Message Banners
              if (widget.controller.error != null)
                _buildErrorBanner(),
              if (widget.controller.showClassroomSuccess)
                _buildSuccessBanner(),

              // Content
              classrooms.isEmpty ? _buildEmptyState(context) : _buildClassroomList(classrooms),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.doNhat,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.doMau.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.doMau, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.controller.error!,
              style: const TextStyle(color: AppColors.doMau, fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: AppColors.doMau),
            onPressed: () => widget.controller.clearError(),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.xanhLaNhat,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.xanhLa.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.xanhLa, size: 20),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Tạo lớp học thành công!',
              style: TextStyle(color: AppColors.xanhLa, fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: AppColors.xanhLa),
            onPressed: () => widget.controller.hideClassroomSuccess(),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.vien),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          // Mock illustration using Icons + Container
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.school, size: 80, color: Color(0xFFE5E7EB)),
          ),
          const SizedBox(height: 24),
          const Text(
            'Chưa có lớp học nào',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu),
          ),
          const SizedBox(height: 12),
          Text(
            'Tạo lớp học để học sinh tham gia và làm bài thi của bạn.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.chuPhu, height: 1.5),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => widget.onShowForm(null),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Tạo lớp đầu tiên'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.tim,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassroomList(List<ClassroomModel> classrooms) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: classrooms.length,
      itemBuilder: (context, index) {
        return _TeacherClassroomCard(
          classroom: classrooms[index],
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => TeacherClassroomDetailScreen(classroom: classrooms[index], controller: widget.controller)));
          },
          onDelete: () => _confirmDelete(classrooms[index]),
        );
      },
    );
  }

  void _navigateToForm(BuildContext context) {
    widget.onShowForm(null);
  }

  void _confirmDelete(ClassroomModel lop) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa lớp học "${lop.tenLop}"? Dữ liệu liên quan có thể bị mất.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () {
              widget.controller.deleteClassroom(lop.id);
              Navigator.pop(context);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _TeacherClassroomCard extends StatelessWidget {
  final ClassroomModel classroom;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _TeacherClassroomCard({
    required this.classroom,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.vien),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.timNhat,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.apartment_rounded, color: AppColors.tim, size: 28),
              ),
              const AppBadge(
                label: 'Đang mở',
                color: AppColors.xanhLa,
                bgColor: AppColors.xanhLaNhat,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            classroom.tenLop,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu),
          ),
          const SizedBox(height: 16),
          // Class Code Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.timNhat.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(
                  'Mã lớp: ',
                  style: TextStyle(fontSize: 14, color: AppColors.chuPhu),
                ),
                Text(
                  classroom.maLop,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.tim, letterSpacing: 1.5),
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: classroom.maLop));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã sao chép mã lớp!'), duration: Duration(seconds: 1)));
                  },
                  child: const Icon(Icons.copy_rounded, size: 18, color: AppColors.tim),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Stats
          const Text('SU', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.chuNhat)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.people_outline, size: 16, color: AppColors.tim),
              const SizedBox(width: 6),
              Text('${classroom.soHocSinh} học sinh', style: const TextStyle(fontSize: 13, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
              const SizedBox(width: 20),
              const Icon(Icons.description_outlined, size: 16, color: AppColors.tim),
              const SizedBox(width: 6),
              Text('${classroom.soDeThis} đề thi', style: const TextStyle(fontSize: 13, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 20),
          // Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Chi tiết'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.xanhChinh,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _actionIconBtn(Icons.edit_outlined, AppColors.chuPhu, () {
                final state = context.findAncestorStateOfType<_TeacherClassroomsScreenState>();
                if (state != null) {
                  state.widget.onShowForm(classroom);
                }
              }),
              const SizedBox(width: 12),
              _actionIconBtn(Icons.delete_outline, Colors.redAccent, onDelete),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionIconBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.vien),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }
}
