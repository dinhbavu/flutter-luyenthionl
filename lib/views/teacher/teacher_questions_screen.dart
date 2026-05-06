import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../models/question_model.dart';
import '../../services/question_service.dart';
import '../../services/subject_service.dart';
import '../../models/subject_model.dart';
import '../shared/app_widgets.dart';

class TeacherQuestionsScreen extends StatefulWidget {
  final VoidCallback onShowForm;
  const TeacherQuestionsScreen({super.key, required this.onShowForm});

  @override
  State<TeacherQuestionsScreen> createState() => _TeacherQuestionsScreenState();
}

class _TeacherQuestionsScreenState extends State<TeacherQuestionsScreen> {
  bool _loading = true;
  List<SubjectModel> _subjects = [];
  List<QuestionModel> _questions = [];
  SubjectModel? _selectedSubject;
  String _searchText = '';
  final _searchCtrl = TextEditingController();

  static const _doKhoColor = {
    1: (AppColors.xanhLa, AppColors.xanhLaNhat, 'Dễ'),
    2: (AppColors.vang, AppColors.vangNhat, 'Trung bình'),
    3: (AppColors.doMau, AppColors.doNhat, 'Khó'),
  };

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    setState(() => _loading = true);
    try {
      final subjects = await SubjectService.fetchSubjects();
      if (mounted) {
        setState(() {
          _subjects = subjects;
          _loading = false;
        });
        // Auto-select first subject
        if (subjects.isNotEmpty) {
          _selectedSubject = subjects.first;
          _loadQuestions(subjects.first.id);
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadQuestions(int monHocId) async {
    setState(() { _loading = true; _questions = []; });
    try {
      final qs = await QuestionService.getQuestionsBySubject(monHocId);
      if (mounted) setState(() { _questions = qs; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<QuestionModel> get _filtered {
    if (_searchText.isEmpty) return _questions;
    return _questions.where((q) => q.noiDung.toLowerCase().contains(_searchText.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top header
        Container(
          color: AppColors.nenTrang,
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Ngân hàng câu hỏi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.chu)),
              SizedBox(height: 2),
              Text('Kho câu hỏi dùng chung theo từng môn học', style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
            ])),
            ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Thêm câu hỏi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.xanhLa,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              onPressed: widget.onShowForm,
            ),
          ]),
        ),
        const Divider(height: 1, color: AppColors.vien),

        // Subject tabs
        if (_subjects.isNotEmpty)
          Container(
            color: AppColors.nenTrang,
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _subjects.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final sub = _subjects[i];
                final isSelected = _selectedSubject?.id == sub.id;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedSubject = sub);
                    _loadQuestions(sub.id);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.xanhChinh : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? AppColors.xanhChinh : AppColors.vien),
                    ),
                    child: Text(
                      sub.ten,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.chuPhu,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm câu hỏi...',
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.chuPhu, size: 20),
              suffixIcon: _searchText.isNotEmpty
                ? IconButton(icon: const Icon(Icons.close_rounded, size: 18), onPressed: () { _searchCtrl.clear(); setState(() => _searchText = ''); })
                : null,
              filled: true,
              fillColor: AppColors.nenTrang,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.xanhChinh, width: 1.5)),
            ),
            onChanged: (v) => setState(() => _searchText = v),
          ),
        ),

        // Question stats row
        if (_questions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Row(children: [
              Text('${_filtered.length} câu hỏi', style: const TextStyle(fontSize: 13, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
              const Spacer(),
              _buildStatChip('Dễ', _questions.where((q) => q.doKho == 1).length, AppColors.xanhLa, AppColors.xanhLaNhat),
              const SizedBox(width: 8),
              _buildStatChip('TB', _questions.where((q) => q.doKho == 2).length, AppColors.vang, AppColors.vangNhat),
              const SizedBox(width: 8),
              _buildStatChip('Khó', _questions.where((q) => q.doKho == 3).length, AppColors.doMau, AppColors.doNhat),
            ]),
          ),

        // Body
        Expanded(
          child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.xanhLa))
            : _subjects.isEmpty
              ? const Center(child: EmptyStateWidget(
                  title: 'Chưa có môn học nào',
                  subtitle: 'Hãy tạo môn học trước để bắt đầu thêm câu hỏi.',
                  icon: Icons.menu_book_outlined))
            : _filtered.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.quiz_outlined, size: 48, color: AppColors.chuNhat),
                  const SizedBox(height: 16),
                  Text(
                    _searchText.isNotEmpty ? 'Không tìm thấy câu hỏi phù hợp' : 'Chưa có câu hỏi nào cho môn học này',
                    style: const TextStyle(color: AppColors.chuPhu, fontSize: 14)),
                  const SizedBox(height: 8),
                  if (_searchText.isEmpty)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Thêm câu hỏi đầu tiên'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.xanhLa),
                      onPressed: widget.onShowForm)
                ]))
            : Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.nenTrang,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.vien),
                  ),
                  child: ListView.separated(
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.vien2),
                    itemBuilder: (context, i) {
                      final q = _filtered[i];
                      final colors = _doKhoColor[q.doKho] ?? (AppColors.chuNhat, AppColors.vien2, 'Không xác định');
                      final correctAns = q.dapAns.where((a) => a.laDung).firstOrNull?.noiDung ?? '';
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 32, height: 32,
                            decoration: BoxDecoration(color: AppColors.xanhNhat, borderRadius: BorderRadius.circular(8)),
                            child: Center(child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.xanhChinh))),
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(q.noiDung,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.chu, height: 1.4)),
                            const SizedBox(height: 8),
                            Row(children: [
                              AppBadge(label: colors.$3.toString(), color: colors.$1 as Color, bgColor: colors.$2 as Color),
                              if (correctAns.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Expanded(child: Text('✓ $correctAns', style: const TextStyle(fontSize: 12, color: AppColors.xanhLa), maxLines: 1, overflow: TextOverflow.ellipsis)),
                              ],
                            ]),
                          ])),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.doMau),
                            onPressed: () => _confirmDelete(q),
                            tooltip: 'Xoá câu hỏi',
                          ),
                        ]),
                      );
                    },
                  ),
                ),
              ),
        ),
      ],
    );
  }

  Widget _buildStatChip(String label, int count, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text('$label: $count', style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w700)),
    );
  }

  void _confirmDelete(QuestionModel q) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận xoá', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Xoá câu hỏi này sẽ ảnh hưởng đến các đề thi đang dùng nó. Bạn có chắc không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Huỷ')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.doMau),
            onPressed: () async {
              Navigator.pop(context);
              await QuestionService.deleteQuestion(q.id);
              if (_selectedSubject != null) _loadQuestions(_selectedSubject!.id);
            },
            child: const Text('Xoá', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
