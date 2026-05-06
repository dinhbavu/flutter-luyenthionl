// ============================================================
// LAYER: View – GUI (Học sinh – Lớp học)
// FILE:  lib/views/student/student_classrooms_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/student_controller.dart';
import '../shared/app_widgets.dart';
import 'student_classroom_detail_screen.dart';

class StudentClassroomsScreen extends StatefulWidget {
  const StudentClassroomsScreen({super.key});

  @override
  State<StudentClassroomsScreen> createState() => _StudentClassroomsScreenState();
}

class _StudentClassroomsScreenState extends State<StudentClassroomsScreen> {
  final _ctrl = StudentController();
  final _maLopCtrl = TextEditingController();
  bool _joining = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ctrl.loadDashboard();
  }

  Future<void> _handleJoin() async {
    if (_maLopCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Vui lòng nhập mã lớp.');
      return;
    }

    setState(() { _joining = true; _error = null; });
    try {
      await _ctrl.joinClassroom(_maLopCtrl.text.trim());
      _maLopCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vào lớp thành công!')));
      }
    } catch (e) {
      setState(() => _error = e.toString().contains('Exception:') ? e.toString().split('Exception:')[1] : e.toString());
    } finally {
      if (mounted) setState(() => _joining = false);
    }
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
              child: const Icon(Icons.school_rounded, color: AppColors.xanhChinh, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Lớp học của tôi', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.chu, letterSpacing: -0.5)),
                Text('Các lớp học bạn đang tham gia', style: TextStyle(fontSize: 13, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
              ]),
            ),
          ]),
          const SizedBox(height: 24),

          // Join Class Banner Card
          _buildJoinCard(),
          const SizedBox(height: 32),

          const Text('Danh sách lớp học', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu)),
          const SizedBox(height: 16),

          ListenableBuilder(
            listenable: _ctrl,
            builder: (_, __) {
              if (_ctrl.loading) return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: AppColors.xanhChinh)));
              if (_ctrl.lopHocList.isEmpty) return _buildEmpty();
              return GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.of(context).size.width > 900 ? 3 : (MediaQuery.of(context).size.width < 600 ? 1 : 2),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 200,
                ),

                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _ctrl.lopHocList.length,
                itemBuilder: (context, index) {
                  final lop = _ctrl.lopHocList[index];
                  return ClassroomCard(
                    tenLop: lop.tenLop,
                    giaoVien: lop.giaoVienName,
                    soHocSinh: lop.soHocSinh,
                    soDeThis: lop.soDeThis,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => StudentClassroomDetailScreen(classroom: lop)));
                    },
                    onLeave: () => _confirmLeave(lop.id, lop.tenLop),
                  );
                },
              );
            },
          ),
        ]),
      ),
    );
  }

  void _confirmLeave(int id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rời khỏi lớp học'),
        content: Text('Bạn có chắc muốn rời khỏi lớp "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _ctrl.leaveClassroom(id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã rời khỏi lớp học.')));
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

  Widget _buildJoinCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: AppColors.xanhChinh.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(children: [
          Positioned(
            right: -30, top: -30,
            child: Icon(Icons.key_rounded, size: 180, color: Colors.white.withOpacity(0.08)),
          ),
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.vpn_key_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Tham gia lớp học mới', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                    SizedBox(height: 4),
                    Text('Nhập mã lớp 6 ký tự do giáo viên cung cấp', style: TextStyle(fontSize: 13, color: Colors.white70)),
                  ]),
                ),
              ]),
              const SizedBox(height: 24),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TextField(
                      controller: _maLopCtrl,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: 'VD: AB12CD',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.15),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.2))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.white, width: 2)),
                      ),
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 4),
                        child: Text(_error!, style: const TextStyle(color: Color(0xFFFECACA), fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                  ]),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _joining ? null : _handleJoin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: Colors.white.withOpacity(0.3))),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: _joining 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Row(children: [
                          Icon(Icons.login_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Tham gia', style: TextStyle(fontWeight: FontWeight.w800)),
                        ]),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildEmpty() => const EmptyStateWidget(
    title: 'Chưa tham gia lớp học nào',
    subtitle: 'Hãy nhập mã lớp từ giáo viên ở trên để bắt đầu học tập!',
    icon: Icons.school_outlined,
  );
}
