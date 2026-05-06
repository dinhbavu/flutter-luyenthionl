import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/question_model.dart';

class QuestionService {
  static final _db = Supabase.instance.client;

  static Future<List<QuestionModel>> getTeacherQuestions(int teacherId) async {
    final response = await _db
        .from('cau_hoi')
        .select('''
          *,
          dap_an (*)
        ''')
        .eq('tao_boi', teacherId)
        .order('id', ascending: false);

    return (response as List).map((e) => QuestionModel.fromJson(e)).toList();
  }

  /// Lấy câu hỏi theo môn học (dùng chung cho tất cả giáo viên)
  static Future<List<QuestionModel>> getQuestionsBySubject(int monHocId) async {
    final response = await _db
        .from('cau_hoi')
        .select('''
          *,
          dap_an (*),
          chuong!inner (id, tieu_de, mon_hoc_id)
        ''')
        .eq('chuong.mon_hoc_id', monHocId)
        .order('id', ascending: false);

    return (response as List).map((e) => QuestionModel.fromJson(e)).toList();
  }

  /// Lấy câu hỏi theo chương
  static Future<List<QuestionModel>> getQuestionsByChapter(int chuongId) async {
    final response = await _db
        .from('cau_hoi')
        .select('*, dap_an (*)')
        .eq('chuong_id', chuongId)
        .order('id', ascending: false);
    return (response as List).map((e) => QuestionModel.fromJson(e)).toList();
  }

  static Future<void> createQuestion({
    required int teacherId,
    required String noiDung,
    required int chuongId,
    required int doKho,
    required String giaiThich,
    required List<Map<String, dynamic>> answers, // { noi_dung: string, la_dung: 1|0 }
  }) async {
    final res = await _db.from('cau_hoi').insert({
      'noi_dung': noiDung,
      'chuong_id': chuongId,
      'do_kho': doKho,
      'giai_thich': giaiThich,
      'tao_boi': teacherId,
      'nguon': 'tu_nhap',
      'tao_luc': DateTime.now().toIso8601String(),
    }).select('id').single();

    final int qId = res['id'] as int;

    final List<Map<String, dynamic>> insertedAnswers = answers.map((a) => {
      'cau_hoi_id': qId,
      'noi_dung': a['noi_dung'],
      'la_dung': a['la_dung'],
      'tao_luc': DateTime.now().toIso8601String(),
    }).toList();

    await _db.from('dap_an').insert(insertedAnswers);
  }

  static Future<void> deleteQuestion(int id) async {
    // 1. Xóa các đáp án của câu hỏi
    await _db.from('dap_an').delete().eq('cau_hoi_id', id);
    // 2. Xóa liên kết trong đề thi (nếu có)
    await _db.from('de_thi_cau_hoi').delete().eq('cau_hoi_id', id);
    // 3. Xóa câu hỏi
    await _db.from('cau_hoi').delete().eq('id', id);
  }
}
