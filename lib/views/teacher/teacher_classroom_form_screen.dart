import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_theme.dart';
import '../../controllers/teacher_controller.dart';
import '../../models/classroom_model.dart';
import '../shared/app_widgets.dart';

class TeacherClassroomFormScreen extends StatefulWidget {
  final TeacherController controller;
  final ClassroomModel? classroom;
  final VoidCallback onBack;
  
  const TeacherClassroomFormScreen({
    super.key, 
    required this.controller,
    this.classroom,
    required this.onBack,
  });

  @override
  State<TeacherClassroomFormScreen> createState() => _TeacherClassroomFormScreenState();
}

class _TeacherClassroomFormScreenState extends State<TeacherClassroomFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tenCtrl;
  late TextEditingController _moTaCtrl;
  bool _hoatDong = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tenCtrl = TextEditingController(text: widget.classroom?.tenLop ?? '');
    _moTaCtrl = TextEditingController(text: widget.classroom?.moTa ?? '');
    _hoatDong = widget.classroom?.hoatDong == 1;
  }

  @override
  void dispose() {
    _tenCtrl.dispose();
    _moTaCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _loading = true);
    try {
      if (widget.classroom == null) {
        await widget.controller.createClassroom(_tenCtrl.text, _moTaCtrl.text);
      } else {
        await widget.controller.editClassroom(
          widget.classroom!.id, 
          _tenCtrl.text, 
          _moTaCtrl.text, 
          _hoatDong ? 1 : 0,
        );
      }
      if (mounted) widget.onBack();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.classroom != null;

    return Scaffold(
      backgroundColor: AppColors.nen,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Screen Title with Back Button
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: widget.onBack,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      splashRadius: 24,
                    ),
                    const SizedBox(width: 16),
                    Text(isEdit ? 'Chỉnh sửa lớp học' : 'Tạo lớp học mới',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu)),
                  ],
                ),
                const SizedBox(height: 24),
                // Breadcrumb
                Row(
                  children: [
                    const Text('Lớp học', style: TextStyle(color: AppColors.chuPhu, fontSize: 13)),
                    const Icon(Icons.chevron_right, size: 16, color: AppColors.chuPhu),
                    if (isEdit) ...[
                      Text(widget.classroom!.tenLop, style: const TextStyle(color: AppColors.chuPhu, fontSize: 13)),
                      const Icon(Icons.chevron_right, size: 16, color: AppColors.chuPhu),
                    ],
                    Text(isEdit ? 'Chỉnh sửa' : 'Tạo mới', style: const TextStyle(color: AppColors.xanhChinh, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
                  const SizedBox(height: 24),
    
                  // Form Header
                  Row(
                    children: [
                      Icon(isEdit ? Icons.edit_note : Icons.add_circle_outline, color: AppColors.tim, size: 24),
                      const SizedBox(width: 8),
                      Text(isEdit ? 'Chỉnh sửa lớp học' : 'Tạo lớp học mới', 
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.chu)),
                    ],
                  ),
                  const SizedBox(height: 24),
    
                  // Main Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.nenTrang,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.vien),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.school_outlined, color: AppColors.tim, size: 20),
                            const SizedBox(width: 8),
                            const Text('Thông tin lớp học', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.chu)),
                            const Spacer(),
                            if (isEdit)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.timNhat,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  widget.classroom!.maLop,
                                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.tim, fontSize: 13, letterSpacing: 1),
                                ),
                              ),
                          ],
                        ),
                        const Divider(height: 40, color: AppColors.vien),
    
                        // Tên lớp
                        const Text('Tên lớp *', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.chu)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _tenCtrl,
                          decoration: InputDecoration(
                            hintText: 'VD: Lớp 10A – Toán học kỳ 2',
                            contentPadding: const EdgeInsets.all(16),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? 'Vui lòng nhập tên lớp' : null,
                        ),
                        const SizedBox(height: 24),
    
                        // Mô tả
                        const Text('Mô tả', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.chu)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _moTaCtrl,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Mô tả ngắn về lớp học...',
                            contentPadding: const EdgeInsets.all(16),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
                          ),
                        ),
                        const SizedBox(height: 24),
    
                        if (isEdit) ...[
                          // Active Checkbox
                          Row(
                            children: [
                              SizedBox(
                                width: 24, height: 24,
                                child: Checkbox(
                                  value: _hoatDong,
                                  onChanged: (v) => setState(() => _hoatDong = v ?? true),
                                  activeColor: AppColors.xanhChinh,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('Lớp học đang hoạt động', 
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.chu)),
                            ],
                          ),
                          const SizedBox(height: 32),
                        ] else ...[
                          // Info box for new class
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.xanhNhat.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.xanhChinh.withOpacity(0.2)),
                            ),
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.info_outline, color: AppColors.xanhChinh, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Mã lớp tự động', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.chu)),
                                      SizedBox(height: 4),
                                      Text(
                                        'Hệ thống sẽ tự sinh mã lớp 6 ký tự. Học sinh dùng mã này để tham gia lớp của bạn. Bạn có thể tạo lại mã bất cứ lúc nào.',
                                        style: TextStyle(fontSize: 13, color: AppColors.chuPhu, height: 1.4),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
    
                        // Buttons
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: _loading ? null : _save,
                                icon: _loading 
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                                  : const Icon(Icons.check, size: 18),
                                label: Text(isEdit ? 'Lưu thay đổi' : 'Tạo lớp học'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.tim,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: widget.onBack,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  side: BorderSide(color: AppColors.vien.withOpacity(0.6)),
                                  backgroundColor: Colors.white,
                                ),
                                child: const Text('Huỷ', style: TextStyle(color: AppColors.chuPhu, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
