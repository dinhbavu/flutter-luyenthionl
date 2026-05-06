import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  static const String _apiKey = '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';
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static Future<String> chatWithAi(String userPrompt, String subject) async {
    final systemPrompt = """
Bạn là một trợ lý giáo dục chuyên nghiệp. 
Nhiệm vụ của bạn là tạo các câu hỏi trắc nghiệm cho môn học: $subject.
LUÔN LUÔN trả về phản hồi dưới định dạng JSON duy nhất, KHÔNG kèm theo văn bản hội thoại bên ngoài:
{
  "questions": [
    {
      "noi_dung": "Nội dung câu hỏi ở đây",
      "do_kho": 1, // 1: Dễ, 2: Trung bình, 3: Khó
      "giai_thich": "Giải thích chi tiết tại sao đáp án đúng lại đúng",
      "answers": [
        {"noi_dung": "Lựa chọn A", "la_dung": 1},
        {"noi_dung": "Lựa chọn B", "la_dung": 0},
        {"noi_dung": "Lựa chọn C", "la_dung": 0},
        {"noi_dung": "Lựa chọn D", "la_dung": 0}
      ]
    }
  ]
}
Mỗi câu hỏi phải có đúng 4 câu trả lời, trong đó có đúng 1 câu trả lời đúng (la_dung: 1).
Sử dụng tiếng Việt cho tất cả các nội dung.
""";

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile',
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': userPrompt},
          ],
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('Lỗi khi gọi AI API: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối AI: $e');
    }
  }
}
