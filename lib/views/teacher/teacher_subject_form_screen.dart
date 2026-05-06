import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/teacher_controller.dart';
import '../../models/subject_model.dart';
import '../shared/app_widgets.dart';

class TeacherSubjectFormScreen extends StatefulWidget {
  final TeacherController controller;
  final SubjectModel? subject; // If null, we are adding
  final VoidCallback onBack;
  const TeacherSubjectFormScreen({super.key, required this.controller, this.subject, required this.onBack});

  @override
  State<TeacherSubjectFormScreen> createState() => _TeacherSubjectFormScreenState();
}

class _TeacherSubjectFormScreenState extends State<TeacherSubjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tenCtrl;
  late TextEditingController _moTaCtrl;
  bool _hoatDong = true;

  @override
  void initState() {
    super.initState();
    _tenCtrl = TextEditingController(text: widget.subject?.ten ?? '');
    _moTaCtrl = TextEditingController(text: widget.subject?.moTa ?? '');
    _hoatDong = widget.subject?.hoatDong == 1;
  }

  @override
  void dispose() {
    _tenCtrl.dispose();
    _moTaCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      if (widget.subject == null) {
        await widget.controller.addSubject(_tenCtrl.text, _moTaCtrl.text, _hoatDong ? 1 : 0);
      } else {
        await widget.controller.editSubject(widget.subject!.id, _tenCtrl.text, _moTaCtrl.text, _hoatDong ? 1 : 0);
      }
      if (mounted) widget.onBack();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.subject != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Screen Title
            Text(isEdit ? 'Chỉnh sửa môn học' : 'Thêm môn học mới',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu)),
            const SizedBox(height: 4),
            // Header mockup breadcrumb
            Row(
              children: [
                const Text('Môn học', style: TextStyle(color: AppColors.chuPhu, fontSize: 13)),
                const Icon(Icons.chevron_right, size: 16, color: AppColors.chuPhu),
                Text(isEdit ? 'Chỉnh sửa' : 'Thêm mới', style: const TextStyle(color: AppColors.xanhChinh, fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 20),

            // Back button
            OutlinedButton.icon(
              icon: const Icon(Icons.arrow_back, size: 18, color: AppColors.chu),
              label: const Text('Quay lại', style: TextStyle(color: AppColors.chu, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: BorderSide(color: AppColors.vien.withOpacity(0.6)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: widget.onBack,
            ),
            const SizedBox(height: 24),
              
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.nenTrang,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.vien),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.book_outlined, color: AppColors.xanhChinh, size: 20),
                        SizedBox(width: 8),
                        Text('Thông tin môn học', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.chu)),
                      ],
                    ),
                    const Divider(height: 32, color: AppColors.vien),
                    
                    // Tên môn học
                    const Text('Tên môn học *', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.chu)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _tenCtrl,
                      decoration: InputDecoration(
                        hintText: 'VD: Toán học, Vật lý...',
                        hintStyle: TextStyle(color: AppColors.chuNhat, fontSize: 14),
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Vui lòng nhập tên môn học' : null,
                    ),
                    const SizedBox(height: 20),
                    
                    // Mô tả
                    const Text('Mô tả', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.chu)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _moTaCtrl,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Mô tả nội dung môn học...',
                        hintStyle: TextStyle(color: AppColors.chuNhat, fontSize: 14),
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Trạng thái
                    const Text('Trạng thái', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.chu)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Switch(
                          value: _hoatDong,
                          onChanged: (v) => setState(() => _hoatDong = v),
                          activeColor: AppColors.xanhChinh,
                        ),
                        const SizedBox(width: 8),
                        Text(_hoatDong ? 'Hiển thị cho học sinh' : 'Ẩn với học sinh', 
                          style: TextStyle(fontSize: 14, color: AppColors.chuPhu)),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: widget.onBack,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      side: BorderSide(color: AppColors.vien.withOpacity(0.6)),
                      backgroundColor: Colors.white,
                    ),
                    child: const Text('Hủy', style: TextStyle(color: AppColors.chu, fontWeight: FontWeight.w600)),
                  ),
                  ElevatedButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Lưu môn học'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.xanhChinh,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),

            ],
          ),
        ),
      );
  }
}
