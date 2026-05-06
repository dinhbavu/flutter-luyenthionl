import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/teacher_controller.dart';
import '../../models/subject_model.dart';
import '../shared/app_widgets.dart';
import 'teacher_subject_form_screen.dart';
import 'teacher_subject_detail_screen.dart';

class TeacherSubjectsScreen extends StatefulWidget {
  final TeacherController controller;
  const TeacherSubjectsScreen({super.key, required this.controller});

  @override
  State<TeacherSubjectsScreen> createState() => _TeacherSubjectsScreenState();
}

class _TeacherSubjectsScreenState extends State<TeacherSubjectsScreen> {
  bool _showForm = false;
  bool _showDetail = false;
  SubjectModel? _editingSubject;
  SubjectModel? _detailSubject;

  @override
  void initState() {
    super.initState();
    widget.controller.loadSubjects();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        if (_showDetail && _detailSubject != null) {
          return TeacherSubjectDetailScreen(
            subject: _detailSubject!,
            onBack: () => setState(() { _showDetail = false; _detailSubject = null; }),
          );
        }

        if (_showForm) {
          return TeacherSubjectFormScreen(
            controller: widget.controller,
            subject: _editingSubject,
            onBack: () {
              setState(() {
                _showForm = false;
                _editingSubject = null;
              });
            },
          );
        }

        return Container(
          color: AppColors.nen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.fromLTRB(isMobile ? 16 : 24, isMobile ? 12 : 24, isMobile ? 16 : 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Môn học',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Quản lý danh sách môn học',
                      style: TextStyle(fontSize: 13, color: AppColors.chuPhu),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _editingSubject = null;
                          _showForm = true;
                        });
                      },
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Thêm môn học'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.xanhChinh,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // List Content (Table)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.nenTrang,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.vien),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Table Header
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                          ),
                          child: Row(
                            children: [
                              Expanded(flex: 4, child: Text('TÊN MÔN HỌC', style: _headerStyle())),
                              if (!isMobile) Expanded(flex: 3, child: Text('MÔ TẢ', style: _headerStyle())),
                              Expanded(flex: 2, child: Text('SỐ CÂU', style: _headerStyle(), textAlign: TextAlign.center)),
                              Expanded(flex: 3, child: Text('TRẠNG THÁI', style: _headerStyle(), textAlign: TextAlign.center)),
                              const SizedBox(width: 32), // space for actions
                            ],
                          ),
                        ),
                        // Table Body
                        Expanded(
                          child: widget.controller.loading
                              ? const Center(child: CircularProgressIndicator(color: AppColors.tim))
                              : widget.controller.subjectList.isEmpty
                                  ? const Center(
                                      child: Text('Chưa có môn học nào', style: TextStyle(color: AppColors.chuPhu, fontSize: 14, fontWeight: FontWeight.w500)),
                                    )
                                  : _buildSubjectList(isMobile),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  TextStyle _headerStyle() => const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.chuPhu, letterSpacing: 0.5);

  Widget _buildSubjectList(bool isMobile) {
    final list = widget.controller.subjectList;
    return ListView.separated(
      itemCount: list.length,
      padding: EdgeInsets.zero,
      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.vien),
      itemBuilder: (context, index) {
        final sub = list[index];
        return InkWell(
          onTap: () => setState(() { _detailSubject = sub; _showDetail = true; }),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // TÊN MÔN HỌC
                Expanded(
                  flex: 4,
                  child: Row(
                    children: [
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.xanhChinh.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.menu_book_rounded, color: AppColors.xanhChinh, size: 16),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(sub.ten, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.chu)),
                      ),
                    ],
                  ),
                ),
                // MÔ TẢ
                if (!isMobile)
                  Expanded(
                    flex: 3,
                    child: Text(sub.moTa ?? 'Chưa có mô tả', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.chuPhu)),
                  ),
                // SỐ CÂU HỎI
                Expanded(
                  flex: 2,
                  child: Text('${sub.soCauHoi}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chu)),
                ),
                // TRẠNG THÁI
                Expanded(
                  flex: 3,
                  child: Center(
                    child: AppBadge(
                      label: sub.hoatDong == 1 ? 'Hoạt động' : 'Ngưng',
                      color: sub.hoatDong == 1 ? AppColors.xanhLa : AppColors.cam,
                      bgColor: sub.hoatDong == 1 ? AppColors.xanhLaNhat : AppColors.camNhat,
                    ),
                  ),
                ),
                // HÀNH ĐỘNG
                SizedBox(
                  width: 32,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.more_vert_rounded, size: 20, color: AppColors.chuNhat),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    onSelected: (val) {
                      if (val == 'chapters') {
                        setState(() { _detailSubject = sub; _showDetail = true; });
                      } else if (val == 'edit') {
                        setState(() {
                          _editingSubject = sub;
                          _showForm = true;
                        });
                      } else if (val == 'delete') {
                        _confirmDelete(sub);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'chapters', child: Row(children: [Icon(Icons.list_alt_rounded, size: 18, color: AppColors.xanhChinh), SizedBox(width: 10), Text('Quản lý chương', style: TextStyle(fontSize: 13))])),
                      const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 10), Text('Chỉnh sửa', style: TextStyle(fontSize: 13))])),
                      const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 18, color: Colors.redAccent), SizedBox(width: 10), Text('Xóa môn học', style: TextStyle(color: Colors.redAccent, fontSize: 13))])),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(SubjectModel sub) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa môn học "${sub.ten}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () {
              widget.controller.deleteSubject(sub.id);
              Navigator.pop(context);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
