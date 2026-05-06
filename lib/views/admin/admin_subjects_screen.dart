import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/admin_subject_controller.dart';

class AdminSubjectsScreen extends StatefulWidget {
  final AdminController? adminController;
  const AdminSubjectsScreen({super.key, this.adminController});

  @override
  State<AdminSubjectsScreen> createState() => _AdminSubjectsScreenState();
}

class _AdminSubjectsScreenState extends State<AdminSubjectsScreen> {
  final _ctrl = AdminSubjectController();

  static const _icons = [
    Icons.calculate_outlined, Icons.science_outlined,
    Icons.biotech_outlined, Icons.nature_outlined,
    Icons.history_edu_outlined, Icons.map_outlined,
    Icons.language_outlined, Icons.computer_outlined,
  ];
  static const _colors = [
    AppColors.xanhChinh, AppColors.tim,
    AppColors.xanhLa, AppColors.cam,
    AppColors.vang, AppColors.doMau,
    AppColors.xanhChinh, AppColors.chuNhat,
  ];

  @override
  void initState() {
    super.initState();
    _ctrl.loadSubjects();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Quản lý môn học', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu)),
            Text('Danh sách môn học và số lượng câu hỏi', style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
          ])),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Thêm môn học'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.xanhLa),
            onPressed: () => _showAddEditSubjectDialog(context),
          ),
        ]),
        const SizedBox(height: 24),

        ListenableBuilder(
          listenable: _ctrl,
          builder: (context, child) {
            if (_ctrl.loading) {
              return const Center(child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: AppColors.xanhLa),
              ));
            }

            if (_ctrl.subjects.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Text('Chưa có môn học nào', style: TextStyle(color: AppColors.chuNhat)),
              );
            }

            return GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width > 900 ? 3 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14, mainAxisSpacing: 14,
              childAspectRatio: 1.3,
              children: _ctrl.subjects.asMap().entries.map((entry) {
                final i = entry.key;
                final s = entry.value;
                final color = _colors[i % _colors.length];
                final icon = _icons[i % _icons.length];

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.nenTrang,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.vien),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 6)],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(10)),
                        child: Icon(icon, color: color, size: 20),
                      ),
                      const Spacer(),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 18, color: AppColors.chuNhat),
                        onSelected: (val) async {
                          if (val == 'edit') {
                            _showAddEditSubjectDialog(context, subject: s);
                          } else if (val == 'delete') {
                            await _ctrl.deleteSubject(s.id);
                            widget.adminController?.loadDashboard(force: true);
                          } else if (val == 'chapters') {
                            _showChaptersDialog(context, s.id, s.ten);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'chapters', child: Text('Quản lý chương')),
                          const PopupMenuItem(value: 'edit',   child: Text('Chỉnh sửa')),
                          const PopupMenuItem(value: 'delete', child: Text('Xoá')),
                        ],
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Text(s.ten, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.chu), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Row(children: [
                      _chip('${s.soChuong} chương',   AppColors.chuNhat),
                      const SizedBox(width: 6),
                      _chip('${s.soCauHoi} câu hỏi',  color),
                    ]),
                  ]),
                );
              }).toList(),
            );
          },
        ),
      ]),
    );
  }

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color.withOpacity(.1), borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
  );

  void _showAddEditSubjectDialog(BuildContext ctx, {var subject}) {
    final tenCtrl = TextEditingController(text: subject?.ten ?? '');
    final moTaCtrl = TextEditingController(text: subject?.moTa ?? '');

    showDialog(context: ctx, builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(subject == null ? 'Thêm môn học' : 'Sửa môn học', style: const TextStyle(fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: tenCtrl, decoration: const InputDecoration(labelText: 'Tên môn học')),
        const SizedBox(height: 12),
        TextField(controller: moTaCtrl, decoration: const InputDecoration(labelText: 'Mô tả (tuỳ chọn)')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Huỷ')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.xanhLa),
          onPressed: () async {
            if (tenCtrl.text.isNotEmpty) {
              if (subject == null) {
                await _ctrl.addSubject(tenCtrl.text, moTaCtrl.text.isEmpty ? null : moTaCtrl.text);
              } else {
                await _ctrl.editSubject(subject.id, tenCtrl.text, moTaCtrl.text.isEmpty ? null : moTaCtrl.text);
              }
              widget.adminController?.loadDashboard(force: true);
              if (mounted) Navigator.pop(context);
            }
          },
          child: const Text('Lưu'),
        ),
      ],
    ));
  }

  void _showChaptersDialog(BuildContext context, int subjectId, String subjectName) {
    _ctrl.loadChapters(subjectId);

    showDialog(context: context, builder: (ctx) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 600,
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Quản lý chương - $subjectName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
            ]),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Thêm chương'),
              onPressed: () => _showAddEditChapterDialog(context, subjectId),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: ListenableBuilder(
                  listenable: _ctrl,
                  builder: (context, _) {
                    final chapters = _ctrl.chaptersBySubject[subjectId] ?? [];
                    if (chapters.isEmpty) return const Text('Chưa có chương nào.');
                    return Column(
                      children: chapters.map((c) => ListTile(
                        title: Text(c.tieuDe, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${c.soCauHoi} câu hỏi'),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(icon: const Icon(Icons.edit, size: 18, color: AppColors.xanhChinh), onPressed: () => _showAddEditChapterDialog(context, subjectId, chapter: c)),
                          IconButton(icon: const Icon(Icons.delete, size: 18, color: AppColors.doMau), onPressed: () => _ctrl.deleteChapter(c.id, subjectId)),
                        ]),
                      )).toList(),
                    );
                  },
                ),
              ),
            ),
          ]),
        ),
      );
    });
  }

  void _showAddEditChapterDialog(BuildContext ctx, int subjectId, {var chapter}) {
    final tieuDeCtrl = TextEditingController(text: chapter?.tieuDe ?? '');
    final moTaCtrl = TextEditingController(text: chapter?.moTa ?? '');

    showDialog(context: ctx, builder: (context) => AlertDialog(
      title: Text(chapter == null ? 'Thêm chương' : 'Sửa chương'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: tieuDeCtrl, decoration: const InputDecoration(labelText: 'Tiêu đề')),
        const SizedBox(height: 12),
        TextField(controller: moTaCtrl, decoration: const InputDecoration(labelText: 'Mô tả (tuỳ chọn)')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Huỷ')),
        ElevatedButton(
          onPressed: () {
            if (tieuDeCtrl.text.isNotEmpty) {
              if (chapter == null) {
                _ctrl.addChapter(subjectId, tieuDeCtrl.text, moTaCtrl.text.isEmpty ? null : moTaCtrl.text);
              } else {
                _ctrl.editChapter(chapter.id, subjectId, tieuDeCtrl.text, moTaCtrl.text.isEmpty ? null : moTaCtrl.text);
              }
              Navigator.pop(context);
            }
          },
          child: const Text('Lưu'),
        ),
      ],
    ));
  }
}

