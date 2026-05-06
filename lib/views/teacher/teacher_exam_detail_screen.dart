import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../models/exam_model.dart';
import '../../models/question_model.dart';
import '../../services/exam_service.dart';
import '../../services/question_service.dart';

class TeacherExamDetailScreen extends StatefulWidget {
  final ExamModel exam;

  const TeacherExamDetailScreen({super.key, required this.exam});

  @override
  State<TeacherExamDetailScreen> createState() => _TeacherExamDetailScreenState();
}

class _TeacherExamDetailScreenState extends State<TeacherExamDetailScreen> {
  bool _loading = true;
  List<QuestionModel> _questions = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final qs = await ExamService.getExamQuestions(widget.exam.id);
      if (mounted) {
        setState(() {
          _questions = qs;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading exam questions: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _removeQuestion(int questionId) async {
    await ExamService.removeQuestionFromExam(widget.exam.id, questionId);
    _loadData();
  }

  Future<void> _addQuestion(int questionId) async {
    try {
      // Thông báo đang xử lý
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đang thêm câu hỏi...'), duration: Duration(milliseconds: 500)),
      );
      
      await ExamService.addQuestionToExam(widget.exam.id, questionId);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã thêm câu hỏi thành công!'), backgroundColor: AppColors.xanhLa),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showAddQuestionSheet() async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        // Lấy câu hỏi dùng chung theo môn học của đề thi
        Future<List<QuestionModel>> fetchFuture;
        if (widget.exam.monHocId != null && widget.exam.monHocId! > 0) {
          fetchFuture = QuestionService.getQuestionsBySubject(widget.exam.monHocId!);
        } else {
          // Fallback: Lấy tất cả câu hỏi của giáo viên nếu monHocId không hợp lệ
          fetchFuture = QuestionService.getTeacherQuestions(widget.exam.taoBoi);
        }
        return FutureBuilder<List<QuestionModel>>(
          future: fetchFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox(height: 300, child: Center(child: CircularProgressIndicator(color: AppColors.cam)));
            }
            final allQs = snapshot.data!;
            final existingIds = _questions.map((q) => q.id).toSet();
            final availableQs = allQs.where((q) => !existingIds.contains(q.id)).toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.6,
              maxChildSize: 0.9,
              builder: (context, scrollCtrl) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Chọn câu hỏi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu)),
                        IconButton(
                          icon: const Icon(Icons.close, color: AppColors.chuPhu),
                          onPressed: () => Navigator.pop(context),
                        )
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.vien),
                  if (availableQs.isEmpty)
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.search_off, size: 48, color: Colors.grey.withOpacity(0.5)),
                              const SizedBox(height: 16),
                              Text(
                                widget.exam.monHocId != null && widget.exam.monHocId! > 0
                                  ? 'Không tìm thấy câu hỏi nào cho môn "${widget.exam.monHoc ?? 'này'}".'
                                  : 'Bạn chưa có câu hỏi nào trong ngân hàng.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppColors.chuPhu, fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Hãy vào mục "Câu hỏi" ở menu bên trái để tạo câu hỏi trước nhé!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.chuPhu, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        controller: scrollCtrl,
                        itemCount: availableQs.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, indent: 24, endIndent: 24, color: AppColors.vien2),
                        itemBuilder: (context, index) {
                          final q = availableQs[index];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            title: Text(q.noiDung, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.chu)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('Độ khó: ${q.doKho}  •  Dạng: ${q.nguon}', style: const TextStyle(fontSize: 12, color: AppColors.chuPhu)),
                            ),
                             trailing: TextButton(
                               style: TextButton.styleFrom(
                                 backgroundColor: AppColors.xanhNhat,
                                 foregroundColor: AppColors.xanhChinh,
                                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                 padding: const EdgeInsets.symmetric(horizontal: 12),
                               ),
                               onPressed: () {
                                 Navigator.pop(context); // Đóng ngay để tạo cảm giác mượt mà
                                 _addQuestion(q.id);
                               },
                               child: const Text('Thêm', style: TextStyle(fontWeight: FontWeight.bold)),
                             ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.nen,
      appBar: AppBar(
        title: const Text('Chi tiết đề thi', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.chu,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.vien, height: 1),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.tim))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Exam info card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.tim.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.tim.withOpacity(0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.exam.tieuDe, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.chu, letterSpacing: -0.5)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildInfoChip(Icons.timer_outlined, '${widget.exam.thoiGian} phút', AppColors.cam),
                            _buildInfoChip(Icons.format_list_numbered_rounded, '${widget.exam.soCauHoi} câu (Cấu hình)', AppColors.xanhChinh),
                            _buildInfoChip(Icons.book_outlined, widget.exam.monHoc ?? 'Không rõ', AppColors.tim),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Questions list header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(text: 'Danh sách câu hỏi ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu)),
                            TextSpan(text: '(${_questions.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.tim)),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Thêm câu hỏi'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.tim,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        onPressed: _showAddQuestionSheet,
                      )
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_questions.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 60),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.vien),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.quiz_outlined, size: 48, color: AppColors.chuNhat.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          const Text('Chưa có câu hỏi nào trong đề thi này', style: TextStyle(color: AppColors.chuPhu, fontSize: 14)),
                        ],
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _questions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final q = _questions[index];
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.vien),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: AppColors.nen, borderRadius: BorderRadius.circular(8)),
                                  child: Text('Câu ${index + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.chuPhu)),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(q.noiDung, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.chu, height: 1.5)),
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: q.dapAns.map((a) => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: a.laDung ? AppColors.xanhLaNhat : AppColors.nen,
                                            border: Border.all(color: a.laDung ? AppColors.xanhLa.withOpacity(0.3) : AppColors.vien),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            a.noiDung,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: a.laDung ? AppColors.xanhLa : AppColors.chuPhu,
                                              fontWeight: a.laDung ? FontWeight.bold : FontWeight.normal,
                                            ),
                                          ),
                                        )).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.doMau),
                                  tooltip: 'Xóa câu hỏi',
                                  onPressed: () => _removeQuestion(q.id),
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
