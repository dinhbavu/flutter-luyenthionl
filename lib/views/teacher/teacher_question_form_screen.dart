import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../constants/app_theme.dart';
import '../../services/question_service.dart';
import '../../services/auth_service.dart';

class TeacherQuestionFormScreen extends StatefulWidget {
  final VoidCallback onBack;
  const TeacherQuestionFormScreen({super.key, required this.onBack});

  @override
  State<TeacherQuestionFormScreen> createState() => _TeacherQuestionFormScreenState();
}

class _TeacherQuestionFormScreenState extends State<TeacherQuestionFormScreen> {
  final _contentCtrl = TextEditingController();
  final _explainCtrl = TextEditingController();
  int _difficulty = 1;
  int _correctAnswerIndex = 0;
  
  final List<TextEditingController> _answerCtrls = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  bool _isLoading = false;

  // Môn học & Chương
  List<Map<String, dynamic>> _monHocList = [];
  List<Map<String, dynamic>> _chuongList = [];
  int? _selectedMonHocId;
  int? _selectedChuongId;
  bool _loadingData = true;

  @override
  void initState() {
    super.initState();
    _loadMonHoc();
  }

  Future<void> _loadMonHoc() async {
    try {
      final db = Supabase.instance.client;
      final res = await db.from('mon_hoc').select('id, ten').order('id');
      setState(() {
        _monHocList = List<Map<String, dynamic>>.from(res);
        _loadingData = false;
      });
    } catch (e) {
      setState(() => _loadingData = false);
    }
  }

  Future<void> _loadChuong(int monHocId) async {
    setState(() => _chuongList = []);
    try {
      final db = Supabase.instance.client;
      final res = await db.from('chuong').select('id, tieu_de').eq('mon_hoc_id', monHocId).order('thu_tu');
      setState(() {
        _chuongList = List<Map<String, dynamic>>.from(res);
        _selectedChuongId = null;
      });
    } catch (_) {}
  }

  Future<void> _submit() async {
    final parent = context;
    if (_contentCtrl.text.isEmpty) {
      ScaffoldMessenger.of(parent).showSnackBar(const SnackBar(content: Text('Vui lòng nhập nội dung câu hỏi')));
      return;
    }
    if (_selectedChuongId == null) {
      ScaffoldMessenger.of(parent).showSnackBar(const SnackBar(content: Text('Vui lòng chọn Môn học và Chương')));
      return;
    }
    for (var c in _answerCtrls) {
      if (c.text.isEmpty) {
        ScaffoldMessenger.of(parent).showSnackBar(const SnackBar(content: Text('Vui lòng nhập đủ 4 đáp án')));
        return;
      }
    }
    
    final user = AuthService.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      List<Map<String, dynamic>> answers = [];
      for (int i=0; i<_answerCtrls.length; i++) {
        answers.add({
          'noi_dung': _answerCtrls[i].text,
          'la_dung': i == _correctAnswerIndex ? 1 : 0,
        });
      }

      await QuestionService.createQuestion(
        teacherId: user.id,
        noiDung: _contentCtrl.text,
        chuongId: _selectedChuongId!,
        doKho: _difficulty,
        giaiThich: _explainCtrl.text,
        answers: answers,
      );
      
      if (mounted) {
        widget.onBack();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(parent).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
    
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingData) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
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
                  const Text('Thêm câu hỏi mới',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu)),
                ],
              ),
              const SizedBox(height: 24),
                      // Chọn Môn học
                      const Text('Môn học', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      _monHocList.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.doMau.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(children: [
                                Icon(Icons.warning_amber_rounded, color: AppColors.doMau, size: 20),
                                SizedBox(width: 8),
                                Expanded(child: Text('Chưa có môn học nào. Vui lòng tạo môn học trước.',
                                    style: TextStyle(color: AppColors.doMau, fontSize: 13))),
                              ]),
                            )
                          : DropdownButtonFormField<int>(
                              value: _selectedMonHocId,
                              decoration: const InputDecoration(
                                hintText: 'Chọn môn học...',
                                border: OutlineInputBorder(),
                              ),
                              items: _monHocList.map((m) => DropdownMenuItem<int>(
                                value: m['id'] as int,
                                child: Text(m['ten'] as String),
                              )).toList(),
                              onChanged: (v) {
                                setState(() => _selectedMonHocId = v);
                                if (v != null) _loadChuong(v);
                              },
                            ),
                      const SizedBox(height: 16),

                      // Chọn Chương
                      const Text('Chương', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      if (_selectedMonHocId == null)
                        const Text('Vui lòng chọn môn học trước', style: TextStyle(color: AppColors.chuPhu, fontSize: 13))
                      else if (_chuongList.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.cam.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(children: [
                            Icon(Icons.info_outline, color: AppColors.cam, size: 20),
                            SizedBox(width: 8),
                            Expanded(child: Text('Môn học này chưa có chương nào.',
                                style: TextStyle(color: AppColors.cam, fontSize: 13))),
                          ]),
                        )
                      else
                        DropdownButtonFormField<int>(
                          value: _selectedChuongId,
                          decoration: const InputDecoration(
                            hintText: 'Chọn chương...',
                            border: OutlineInputBorder(),
                          ),
                          items: _chuongList.map((c) => DropdownMenuItem<int>(
                            value: c['id'] as int,
                            child: Text(c['tieu_de'] as String),
                          )).toList(),
                          onChanged: (v) => setState(() => _selectedChuongId = v),
                        ),
                      const SizedBox(height: 24),

                      // Nội dung câu hỏi
                      const Text('Nội dung câu hỏi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _contentCtrl,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Nhập nội dung câu hỏi...',
                        ),
                      ),
                      const SizedBox(height: 24),

                      const Text('Độ khó', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Row(
                        children: [
                          Radio<int>(value: 1, groupValue: _difficulty, onChanged: (v) => setState(() => _difficulty=v!)),
                          const Text('Dễ'),
                          const SizedBox(width: 16),
                          Radio<int>(value: 2, groupValue: _difficulty, onChanged: (v) => setState(() => _difficulty=v!)),
                          const Text('Trung bình'),
                          const SizedBox(width: 16),
                          Radio<int>(value: 3, groupValue: _difficulty, onChanged: (v) => setState(() => _difficulty=v!)),
                          const Text('Khó'),
                        ],
                      ),
                      const SizedBox(height: 24),

                      const Text('Các đáp án (Chọn 1 đáp án đúng)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      ...List.generate(4, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Radio<int>(
                                value: index, 
                                groupValue: _correctAnswerIndex, 
                                onChanged: (v) => setState(() => _correctAnswerIndex=v!)
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _answerCtrls[index],
                                  decoration: InputDecoration(
                                    hintText: 'Nhập đáp án ${String.fromCharCode(65+index)}...',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 16),
                      const Text('Giải thích (tuỳ chọn)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _explainCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Giải thích đáp án...',
                        ),
                      ),

                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.xanhChinh,
                            padding: const EdgeInsets.symmetric(vertical: 16)
                          ),
                          child: _isLoading 
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('LƯU CÂU HỎI', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      )
          ],
        ),
      ),
    ),
  );
}
}
