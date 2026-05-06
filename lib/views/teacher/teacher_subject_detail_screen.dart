import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../models/chapter_model.dart';
import '../../models/subject_model.dart';
import '../../services/subject_service.dart';

class TeacherSubjectDetailScreen extends StatefulWidget {
  final SubjectModel subject;
  final VoidCallback onBack;

  const TeacherSubjectDetailScreen({super.key, required this.subject, required this.onBack});

  @override
  State<TeacherSubjectDetailScreen> createState() => _TeacherSubjectDetailScreenState();
}

class _TeacherSubjectDetailScreenState extends State<TeacherSubjectDetailScreen> {
  bool _loading = true;
  List<ChapterModel> _chapters = [];

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  Future<void> _loadChapters() async {
    setState(() => _loading = true);
    try {
      final chapters = await SubjectService.fetchChapters(widget.subject.id);
      if (mounted) setState(() { _chapters = chapters; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showChapterDialog({ChapterModel? editing}) {
    final titleCtrl = TextEditingController(text: editing?.tieuDe ?? '');
    final descCtrl = TextEditingController(text: editing?.moTa ?? '');
    final orderCtrl = TextEditingController(text: editing != null ? '${editing.thuTu}' : '${_chapters.length + 1}');
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            editing == null ? 'Thêm chương mới' : 'Chỉnh sửa chương',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.chu),
          ),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Tiêu đề chương *', hintText: 'VD: Chương 1: Giới thiệu'),
                  validator: (v) => v == null || v.isEmpty ? 'Không được bỏ trống' : null,
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Mô tả (tuỳ chọn)', hintText: 'Mô tả ngắn về chương...'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: orderCtrl,
                  decoration: const InputDecoration(labelText: 'Thứ tự hiển thị'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return null;
                    if (int.tryParse(v) == null) return 'Phải là số nguyên';
                    return null;
                  },
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Huỷ', style: TextStyle(color: AppColors.chuPhu)),
            ),
            ElevatedButton(
              onPressed: saving ? null : () async {
                if (!formKey.currentState!.validate()) return;
                setDlgState(() => saving = true);
                try {
                  final chapter = ChapterModel(
                    id: editing?.id ?? 0,
                    monHocId: widget.subject.id,
                    tieuDe: titleCtrl.text.trim(),
                    moTa: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                    thuTu: int.tryParse(orderCtrl.text) ?? (_chapters.length + 1),
                  );
                  if (editing == null) {
                    await SubjectService.addChapter(chapter);
                  } else {
                    await SubjectService.editChapter(chapter);
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                  await _loadChapters();
                } catch (e) {
                  setDlgState(() => saving = false);
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.xanhChinh,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(editing == null ? 'Thêm chương' : 'Lưu thay đổi', style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteChapter(ChapterModel chapter) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận xoá', style: TextStyle(fontWeight: FontWeight.w800)),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(color: AppColors.chu, fontSize: 14, height: 1.5),
            children: [
              const TextSpan(text: 'Bạn có chắc muốn xoá chương '),
              TextSpan(text: '"${chapter.tieuDe}"', style: const TextStyle(fontWeight: FontWeight.bold)),
              const TextSpan(text: '?\n\n⚠️ Tất cả câu hỏi thuộc chương này cũng sẽ bị xoá.'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Huỷ')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.doMau),
            onPressed: () async {
              Navigator.pop(context);
              await SubjectService.deleteChapter(chapter.id);
              _loadChapters();
            },
            child: const Text('Xoá', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          color: AppColors.nenTrang,
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Breadcrumb
            InkWell(
              onTap: widget.onBack,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.arrow_back_ios_rounded, size: 14, color: AppColors.chuPhu),
                const SizedBox(width: 4),
                const Text('Môn học', style: TextStyle(fontSize: 13, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
              ]),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.xanhNhat, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.menu_book_rounded, color: AppColors.xanhChinh, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.subject.ten, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.chu)),
                if (widget.subject.moTa != null && widget.subject.moTa!.isNotEmpty)
                  Text(widget.subject.moTa!, style: const TextStyle(fontSize: 13, color: AppColors.chuPhu)),
              ])),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Thêm chương'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.xanhChinh,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                onPressed: () => _showChapterDialog(),
              ),
            ]),
          ]),
        ),
        const Divider(height: 1, color: AppColors.vien),

        // Chapter list
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.xanhChinh))
              : _chapters.isEmpty
                  ? Center(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(color: AppColors.xanhNhat, shape: BoxShape.circle),
                          child: const Icon(Icons.folder_open_rounded, size: 48, color: AppColors.xanhChinh),
                        ),
                        const SizedBox(height: 16),
                        const Text('Chưa có chương nào', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.chu)),
                        const SizedBox(height: 8),
                        const Text('Bấm "Thêm chương" để tạo chương đầu tiên', style: TextStyle(color: AppColors.chuPhu, fontSize: 13)),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text('Thêm chương đầu tiên'),
                          onPressed: () => _showChapterDialog(),
                        ),
                      ]),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Danh sách chương (${_chapters.length})',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.chu)),
                        const SizedBox(height: 16),
                        Expanded(
                          child: ListView.separated(
                            itemCount: _chapters.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, i) {
                              final ch = _chapters[i];
                              return Container(
                                decoration: BoxDecoration(
                                  color: AppColors.nenTrang,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.vien),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 3))],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                  leading: Container(
                                    width: 40, height: 40,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF3B82F6)]),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                                    ),
                                  ),
                                  title: Text(ch.tieuDe, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.chu, fontSize: 14)),
                                  subtitle: Row(children: [
                                    const SizedBox(height: 4),
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.xanhLaNhat,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text('${ch.soCauHoi} câu hỏi', style: const TextStyle(fontSize: 11, color: AppColors.xanhLa, fontWeight: FontWeight.w700)),
                                    ),
                                    if (ch.moTa != null && ch.moTa!.isNotEmpty) ...[
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(ch.moTa!, style: const TextStyle(fontSize: 12, color: AppColors.chuPhu), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    ],
                                  ]),
                                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_rounded, size: 18, color: AppColors.xanhChinh),
                                      onPressed: () => _showChapterDialog(editing: ch),
                                      tooltip: 'Chỉnh sửa chương',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.doMau),
                                      onPressed: () => _confirmDeleteChapter(ch),
                                      tooltip: 'Xoá chương',
                                    ),
                                  ]),
                                ),
                              );
                            },
                          ),
                        ),
                      ]),
                    ),
        ),
      ],
    );
  }
}
