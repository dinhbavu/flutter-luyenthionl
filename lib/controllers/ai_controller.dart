import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/question_service.dart';

class AiMessage {
  final String text;
  final bool isUser;
  final List<dynamic>? questions; 

  AiMessage({required this.text, required this.isUser, this.questions});
}

class AiController extends ChangeNotifier {
  final List<AiMessage> messages = [];
  bool loading = false;

  void addMessage(String text, bool isUser, {List<dynamic>? questions}) {
    messages.add(AiMessage(text: text, isUser: isUser, questions: questions));
    notifyListeners();
  }

  Future<void> sendMessage(String text, String subject) async {
    if (text.trim().isEmpty) return;

    addMessage(text, true);
    loading = true;
    notifyListeners();

    try {
      final response = await AiService.chatWithAi(text, subject);
      
      List<dynamic>? questions;
      String cleanText = response;

      try {
        // Tìm đoạn JSON trong phản hồi của AI
        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(response);
        if (jsonMatch != null) {
          final jsonStr = jsonMatch.group(0)!;
          final data = jsonDecode(jsonStr);
          questions = data['questions'];
          cleanText = "Dưới đây là ${questions?.length ?? 0} câu hỏi tôi vừa tạo cho môn $subject. Bạn hãy kiểm tra lại và nhấn 'Lưu' để thêm vào kho câu hỏi nhé!";
        }
      } catch (e) {
        debugPrint('Lỗi bóc tách JSON AI: $e');
      }

      addMessage(cleanText, false, questions: questions);
    } catch (e) {
      addMessage("Xin lỗi, tôi gặp lỗi khi kết nối: $e", false);
    }

    loading = false;
    notifyListeners();
  }

  Future<bool> saveQuestionToDb({
    required int teacherId,
    required int? chuongId,
    required Map<String, dynamic> qData,
  }) async {
    if (chuongId == null) return false;
    
    try {
      await QuestionService.createQuestion(
        teacherId: teacherId,
        noiDung: qData['noi_dung'],
        chuongId: chuongId,
        doKho: qData['do_kho'] ?? 1,
        giaiThich: qData['giai_thich'] ?? '',
        answers: (qData['answers'] as List).map((a) => {
          'noi_dung': a['noi_dung'],
          'la_dung': a['la_dung'] == 1 ? 1 : 0,
        }).toList().cast<Map<String, dynamic>>(),
      );
      return true;
    } catch (e) {
      debugPrint('Lỗi khi lưu câu hỏi từ AI: $e');
      return false;
    }
  }

  Future<int> saveMultipleQuestions({
    required int teacherId,
    required int? chuongId,
    required List<dynamic> questions,
  }) async {
    if (chuongId == null || questions.isEmpty) return 0;
    int count = 0;
    for (var q in questions) {
      final success = await saveQuestionToDb(
        teacherId: teacherId,
        chuongId: chuongId,
        qData: Map<String, dynamic>.from(q),
      );
      if (success) count++;
    }
    return count;
  }

  void clearChat() {
    messages.clear();
    notifyListeners();
  }
}
