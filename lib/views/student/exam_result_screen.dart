import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/exam_service.dart';
import '../../models/question_model.dart';

class ExamResultScreen extends StatefulWidget {
  final int attemptId;
  final double score;
  final int correctCount;
  final int totalCount;
  final int timeSpent;

  const ExamResultScreen({
    super.key,
    required this.attemptId,
    required this.score,
    required this.correctCount,
    required this.totalCount,
    required this.timeSpent,
  });

  @override
  State<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends State<ExamResultScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _details = [];

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final details = await ExamService.getAttemptDetails(widget.attemptId);
      setState(() {
        _details = details;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading exam result details: $e');
      setState(() => _isLoading = false);
    }
  }

  String _formatTime(int seconds) {
    if (seconds < 0) return '0p';
    int m = seconds ~/ 60;
    int s = seconds % 60;
    return '${m}p ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kết quả làm bài'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.xanhChinh))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    children: [
                      // Result Summary
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.vien),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.05), blurRadius: 10)],
                        ),
                        child: Column(
                          children: [
                            const Text('KẾT QUẢ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.chuPhu, letterSpacing: 2)),
                            const SizedBox(height: 16),
                            Text(
                              '${widget.score.toStringAsFixed(1)}',
                              style: TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: widget.score >= 5 ? AppColors.xanhLa : AppColors.doMau),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.score >= 5 ? 'Chúc mừng bạn đã hoàn thành bài thi!' : 'Hãy cố gắng hơn trong lần tới!',
                              style: const TextStyle(fontSize: 16, color: AppColors.chu),
                            ),
                            const SizedBox(height: 32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _statBox('Số câu đúng', '${widget.correctCount}/${widget.totalCount}', AppColors.xanhLa),
                                _statBox('Thời gian', _formatTime(widget.timeSpent), AppColors.cam),
                              ],
                            )
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Chi tiết bài làm', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.chu)),
                      ),
                      const SizedBox(height: 16),

                      // List Questions
                      ..._details.asMap().entries.map((entry) {
                        int index = entry.key;
                        var row = entry.value;
                        final qRaw = row['cau_hoi'];
                        if (qRaw == null) return const SizedBox();
                        
                        final q = QuestionModel.fromJson(qRaw);
                        final selectedId = row['dap_an_id'] as int?;
                        final isCorrectAns = (row['la_dung'] as int? ?? 0) == 1;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isCorrectAns ? AppColors.xanhLa : AppColors.doMau, width: 2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isCorrectAns ? AppColors.xanhLa.withOpacity(0.1) : AppColors.doMau.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Câu ${index + 1}',
                                      style: TextStyle(color: isCorrectAns ? AppColors.xanhLa : AppColors.doMau, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    isCorrectAns ? Icons.check_circle : Icons.cancel,
                                    color: isCorrectAns ? AppColors.xanhLa : AppColors.doMau,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (q.hinhAnh != null && q.hinhAnh!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Image.network(q.hinhAnh!, height: 150, fit: BoxFit.cover, errorBuilder: (_,__,___)=>const SizedBox()),
                                ),
                              Text(q.noiDung, style: const TextStyle(fontSize: 16, color: AppColors.chu)),
                              const SizedBox(height: 16),

                              ...q.dapAns.map((ans) {
                                bool isUserChoice = ans.id == selectedId;
                                bool isCorrectChoice = ans.laDung;
                                
                                Color tileColor = Colors.transparent;
                                Color textColor = AppColors.chu;
                                IconData icon = Icons.circle_outlined;
                                Color iconColor = AppColors.chuPhu;

                                if (isCorrectChoice) {
                                  tileColor = AppColors.xanhLa.withOpacity(0.1);
                                  textColor = AppColors.xanhLa;
                                  icon = Icons.check_circle;
                                  iconColor = AppColors.xanhLa;
                                } else if (isUserChoice) {
                                  tileColor = AppColors.doMau.withOpacity(0.1);
                                  textColor = AppColors.doMau;
                                  icon = Icons.cancel;
                                  iconColor = AppColors.doMau;
                                }

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: tileColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: isUserChoice || isCorrectChoice ? iconColor : AppColors.vien),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(icon, color: iconColor, size: 20),
                                      const SizedBox(width: 12),
                                      Expanded(child: Text(ans.noiDung, style: TextStyle(color: textColor, fontWeight: (isCorrectChoice||isUserChoice) ? FontWeight.bold : FontWeight.normal))),
                                    ],
                                  ),
                                );
                              }).toList(),
                              
                              if (q.giaiThich != null && q.giaiThich!.isNotEmpty)
                                Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(top: 16),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.xanhNhat,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Giải thích:', style: TextStyle(color: AppColors.xanhChinh, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(q.giaiThich!, style: const TextStyle(color: AppColors.chu)),
                                    ],
                                  ),
                                )
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 14, color: AppColors.chuPhu)),
      ],
    );
  }
}
