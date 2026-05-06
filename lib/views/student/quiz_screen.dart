import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../constants/app_theme.dart';
import '../../models/exam_model.dart';
import '../../models/question_model.dart';
import '../../services/exam_service.dart';
import '../../services/auth_service.dart';
import 'exam_result_screen.dart';

class QuizScreen extends StatefulWidget {
  final ExamModel exam;

  const QuizScreen({super.key, required this.exam});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _isLoading = true;
  List<QuestionModel> _questions = [];
  Map<int, int> _selectedAnswers = {}; // cauHoiId -> dapAnId
  int _currentIndex = 0;
  
  // Timer attributes
  int _remainingSeconds = 0;
  Timer? _timer;
  final DateTime _startTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final questions = await ExamService.getExamQuestions(widget.exam.id);
      setState(() {
        _questions = questions;
        _remainingSeconds = widget.exam.thoiGian * 60;
        _isLoading = false;
        _startTimer();
      });
    } catch (e) {
      debugPrint('Error loading questions: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi tải câu hỏi!')));
        Navigator.pop(context);
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        // Hết giờ
        _timer?.cancel();
        _submitExam(isAuto: true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    if (seconds < 0) seconds = 0;
    int h = seconds ~/ 3600;
    int m = (seconds % 3600) ~/ 60;
    int s = seconds % 60;
    if (h > 0) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _selectAnswer(int questionId, int answerId) {
    setState(() {
      _selectedAnswers[questionId] = answerId;
    });
  }

  void _goToQuestion(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _submitExam({bool isAuto = false}) async {
    if (!isAuto) {
      // Xác nhận trước khi nộp
      bool? confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Xác nhận nộp bài'),
          content: Text('Bạn đã làm ${_selectedAnswers.length}/${_questions.length} câu. Bạn có chắc chắn muốn nộp bài?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Huỷ', style: TextStyle(color: AppColors.chuPhu)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.xanhChinh),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Nộp bài'),
            ),
          ],
        )
      );
      if (confirm != true) return;
    }

    // Tiến hành chấm điểm
    _timer?.cancel();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: AppColors.xanhChinh))
    );

    int correctCount = 0;
    for (var q in _questions) {
      final selectedAnsId = _selectedAnswers[q.id];
      if (selectedAnsId != null) {
        final ans = q.dapAns.where((a) => a.id == selectedAnsId).firstOrNull;
        if (ans != null && ans.laDung) {
          correctCount++;
        }
      }
    }
    
    double score = (_questions.isEmpty) ? 0 : (correctCount / _questions.length) * 10;
    final int timeSpent = DateTime.now().difference(_startTime).inSeconds;
    
    // Ghi nhận vào DB
    try {
      final user = AuthService.currentUser!;
      final db = Supabase.instance.client;
      
      // Tạo lượt thi
      final attemptRes = await db.from('luot_thi').insert({
        'de_thi_id': widget.exam.id,
        'nguoi_dung_id': user.id,
        'diem_so': score,
        'so_cau_dung': correctCount,
        'tong_cau': _questions.length,
        'trang_thai': 'da_nop',
        'bat_dau_luc': _startTime.toIso8601String(),
        'nop_luc': DateTime.now().toIso8601String(),
        'thoi_gian_lam': timeSpent,
      }).select('id').single();

      final attemptId = attemptRes['id'];

      // Lưu chi tiết từng câu (lưu toàn bộ các câu, kể cả không chọn)
      if (_questions.isNotEmpty) {
        List<Map<String, dynamic>> answersPayload = [];
        for (var q in _questions) {
          final selectedAnsId = _selectedAnswers[q.id];
          bool isCorrect = false;
          if (selectedAnsId != null) {
            isCorrect = q.dapAns.where((a) => a.id == selectedAnsId).firstOrNull?.laDung ?? false;
          }
          answersPayload.add({
            'luot_thi_id': attemptId,
            'cau_hoi_id': q.id,
            'dap_an_id': selectedAnsId,
            'la_dung': isCorrect ? 1 : 0,
          });
        }
        await db.from('chon_dap_an').insert(answersPayload);
      }

      if (mounted) {
        Navigator.pop(context); // close loading
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ExamResultScreen(
            attemptId: attemptId, 
            score: score, 
            correctCount: correctCount, 
            totalCount: _questions.length,
            timeSpent: timeSpent,
          ))
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // close loading
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi nộp bài: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.xanhChinh)));
    }
    
    if (_questions.isEmpty) {
       return Scaffold(
         appBar: AppBar(title: const Text('Làm bài')),
         body: const Center(child: Text('Đề thi này chưa có câu hỏi nào.')),
       );
    }

    final currentQ = _questions[_currentIndex];

    // Responsive: nếu nhỏ hơn 800 thì dấu sidebar vào bottom sheet hoặc drawer, nhưng ở đây ta có box constraints.
    bool isDesktop = MediaQuery.of(context).size.width > 900;

    Widget mainContent = Expanded(
      child: Column(
        children: [
          // Header (Timer & Submit)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.vien)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: AppColors.doMau),
                    const SizedBox(width: 8),
                    Text(
                      _formatTime(_remainingSeconds),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.doMau),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.xanhChinh,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: () => _submitExam(),
                  child: const Text('Nộp bài', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          
          // Question Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: AppColors.xanhNhat, borderRadius: BorderRadius.circular(20)),
                        child: Text('Câu ${_currentIndex + 1} / ${_questions.length}', style: const TextStyle(color: AppColors.xanhChinh, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (currentQ.hinhAnh != null && currentQ.hinhAnh!.isNotEmpty)
                     Padding(
                       padding: const EdgeInsets.only(bottom: 16),
                       child: ClipRRect(
                         borderRadius: BorderRadius.circular(8),
                         child: Image.network(currentQ.hinhAnh!, height: 200, fit: BoxFit.cover,
                           errorBuilder: (_, __, ___) => const SizedBox(),
                         ),
                       ),
                     ),
                  Text(
                    currentQ.noiDung,
                    style: const TextStyle(fontSize: 18, height: 1.5, color: AppColors.chu),
                  ),
                  const SizedBox(height: 32),
                  ...currentQ.dapAns.map((ans) {
                    bool isSelected = _selectedAnswers[currentQ.id] == ans.id;
                    return InkWell(
                      onTap: () => _selectAnswer(currentQ.id, ans.id),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.xanhNhat : Colors.white,
                          border: Border.all(color: isSelected ? AppColors.xanhChinh : AppColors.vien),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                              color: isSelected ? AppColors.xanhChinh : AppColors.chuPhu,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(ans.noiDung, style: TextStyle(
                              fontSize: 16,
                              color: isSelected ? AppColors.xanhChinh : AppColors.chu,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            ))),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.arrow_back), label: const Text('Câu trước'),
                        onPressed: _currentIndex > 0 ? () => _goToQuestion(_currentIndex - 1) : null,
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.arrow_forward), label: const Text('Câu sau'),
                        onPressed: _currentIndex < _questions.length - 1 ? () => _goToQuestion(_currentIndex + 1) : null,
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );

    Widget sidebarContent = Container(
      width: 320,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: AppColors.vien)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.vien))),
            child: const Text('Danh sách câu hỏi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.chu)),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final q = _questions[index];
                bool isAnswered = _selectedAnswers.containsKey(q.id);
                bool isActive = _currentIndex == index;
                
                Color bgColor = Colors.white;
                Color borderColor = AppColors.vien;
                Color textColor = AppColors.chu;

                if (isActive) {
                  bgColor = AppColors.xanhNhat;
                  borderColor = AppColors.xanhChinh;
                  textColor = AppColors.xanhChinh;
                } else if (isAnswered) {
                  bgColor = AppColors.xanhChinh;
                  borderColor = AppColors.xanhChinh;
                  textColor = Colors.white;
                }

                return InkWell(
                  onTap: () => _goToQuestion(index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border.all(color: borderColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLegendItem(Colors.white, 'Chưa làm', AppColors.vien),
                _buildLegendItem(AppColors.xanhChinh, 'Đã làm', AppColors.xanhChinh),
              ],
            ),
          )
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.nenTrang,
      body: SafeArea(
        child: Row(
          children: [
            mainContent,
            if (isDesktop) sidebarContent,
          ],
        ),
      ),
      // Mở sidebar sheet cho mobile (Nên có nút mở, tạm thời không thêm nhiều UI rườm rà)
      endDrawer: isDesktop ? null : Drawer(child: sidebarContent),
      appBar: isDesktop ? null : AppBar(
        title: Text(widget.exam.tieuDe, style: const TextStyle(fontSize: 16)),
        actions: [
          Builder(builder: (c) => IconButton(icon: const Icon(Icons.grid_view), onPressed: () => Scaffold.of(c).openEndDrawer())),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text, Color border) {
    return Row(
      children: [
        Container(
          width: 16, height: 16,
          decoration: BoxDecoration(color: color, border: Border.all(color: border), borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
