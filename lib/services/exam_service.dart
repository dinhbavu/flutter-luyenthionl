import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exam_model.dart';
import '../models/exam_result_model.dart';
import '../models/question_model.dart';

class ExamService {
  static final _db = Supabase.instance.client;

  // --- HỌC SINH ---
  static Future<List<ExamModel>> getStudentExams(int studentId) async {
    // 1. Lấy tất cả lớp học mà học sinh tham gia
    final lopHocsRes = await _db.from('lop_hoc_hoc_sinh').select('lop_hoc_id').eq('hoc_sinh_id', studentId);
    if (lopHocsRes.isEmpty) return [];
    final List<int> lopHocIds = (lopHocsRes as List).map((e) => e['lop_hoc_id'] as int).toList();

    // 2. Lấy danh sách đề thi của các lớp học đó
    final deThiList = await _db
        .from('lop_hoc_de_thi')
        .select('''
          de_thi (
            *,
            mon_hoc (ten)
          )
        ''')
        .inFilter('lop_hoc_id', lopHocIds);

    // Lọc trùng & map
    final Map<int, ExamModel> uniqueExams = {};
    for (var row in deThiList) {
      if (row['de_thi'] != null) {
        final Map<String, dynamic> dt = row['de_thi'];
        if (dt['trang_thai'] == 'dang_mo') {
          uniqueExams[dt['id'] as int] = ExamModel.fromJson(dt);
        }
      }
    }
    return uniqueExams.values.toList();
  }

  static Future<List<ExamResultModel>> getStudentHistory(int studentId) async {
    final response = await _db
        .from('luot_thi')
        .select('''
          *,
          de_thi (tieu_de)
        ''')
        .eq('nguoi_dung_id', studentId)
        .order('id', ascending: false);
    
    return (response as List).map((e) => ExamResultModel.fromJson(e)).toList();
  }

  // Lấy top 100 theo điểm trung bình (Leaderboard)
  static Future<List<Map<String, dynamic>>> getLeaderboard() async {
    // Supabase RPC or view is better for this. We will aggregate locally if needed, or query luot_thi
    // Note: This is an aggregated calculation.
    // Dữ liệu mẫu tạm thời cho CSDL
    final response = await _db.rpc('get_leaderboard').catchError((_) => []);
    
    // Nếu RPC chưa viết, fallback query group_by locally (có thể chậm nếu nhiều dữ liệu)
    if (response == null || response.isEmpty) {
        final luotThis = await _db.from('luot_thi').select('nguoi_dung_id, diem_so, nguoi_dung(ho_ten, email)').eq('trang_thai', 'da_nop');
        Map<int, List<double>> userScores = {};
        Map<int, String> userNames = {};
        for(var row in luotThis) {
            int uid = row['nguoi_dung_id'] as int;
            double diem = (row['diem_so'] as num).toDouble();
            userScores.putIfAbsent(uid, () => []).add(diem);
            userNames[uid] = row['nguoi_dung']['ho_ten'] ?? 'No Name';
        }
        
        List<Map<String,dynamic>> lb = [];
        userScores.forEach((uid, scores) {
            double avg = scores.reduce((a, b) => a + b) / scores.length;
            lb.add({'id': uid, 'name': userNames[uid], 'average_score': avg, 'total_exams': scores.length});
        });
        lb.sort((a, b) => (b['average_score'] as double).compareTo(a['average_score'] as double));
        return lb.take(20).toList();
    }
    return List<Map<String, dynamic>>.from(response);
  }

  // --- GIÁO VIÊN ---
  static Future<List<ExamModel>> getTeacherExams(int teacherId) async {
    final response = await _db
        .from('de_thi')
        .select('''
          *,
          mon_hoc (ten),
          luot_thi(count)
        ''')
        .eq('tao_boi', teacherId)
        .order('id', ascending: false);

    return (response as List).map((e) => ExamModel.fromJson(e)).toList();
  }

  static Future<void> createExam(Map<String, dynamic> data) async {
    final lopHocIds = data.remove('lop_hoc_ids') as List<int>?;
    
    final res = await _db.from('de_thi').insert(data).select('id').single();
    final examId = res['id'] as int;

    if (lopHocIds != null && lopHocIds.isNotEmpty) {
      final List<Map<String, dynamic>> inserts = lopHocIds.map((lid) => {
        'lop_hoc_id': lid,
        'de_thi_id': examId,
      }).toList();
      await _db.from('lop_hoc_de_thi').insert(inserts);
    }
  }

  static Future<void> deleteExam(int examId) async {
    // 1. Xóa trong bảng liên kết lớp học
    await _db.from('lop_hoc_de_thi').delete().eq('de_thi_id', examId);
    // 2. Xóa danh sách câu hỏi của đề thi
    await _db.from('de_thi_cau_hoi').delete().eq('de_thi_id', examId);
    
    // 3. Xóa kết quả thi của học sinh (nếu có)
    final luotThis = await _db.from('luot_thi').select('id').eq('de_thi_id', examId);
    if (luotThis.isNotEmpty) {
      final ids = (luotThis as List).map((l) => l['id'] as int).toList();
      // Xóa các câu trả lời chi tiết trước
      await _db.from('chon_dap_an').delete().inFilter('luot_thi_id', ids);
      // Xóa các bản ghi lượt thi
      await _db.from('luot_thi').delete().inFilter('id', ids);
    }

    // 4. Xóa chính đề thi
    await _db.from('de_thi').delete().eq('id', examId);
  }

  static Future<List<QuestionModel>> getExamQuestions(int examId) async {
    final response = await _db
        .from('de_thi_cau_hoi')
        .select('''
          cau_hoi (
            *,
            dap_an (*)
          )
        ''')
        .eq('de_thi_id', examId)
        .order('thu_tu', ascending: true);
    
    List<QuestionModel> questions = [];
    for(var row in response) {
      if (row['cau_hoi'] != null) {
        questions.add(QuestionModel.fromJson(row['cau_hoi']));
      }
    }
    return questions;
  }

  static Future<List<Map<String, dynamic>>> getAttemptDetails(int attemptId) async {
    final res = await _db.from('chon_dap_an').select('''
      *,
      cau_hoi (
        *,
        dap_an (*)
      )
    ''').eq('luot_thi_id', attemptId);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<void> addQuestionToExam(int examId, int questionId, [int thuTu = 0]) async {
    await _db.from('de_thi_cau_hoi').insert({
      'de_thi_id': examId,
      'cau_hoi_id': questionId,
      'thu_tu': thuTu,
    });
  }

  static Future<void> removeQuestionFromExam(int examId, int questionId) async {
    await _db.from('de_thi_cau_hoi').delete().eq('de_thi_id', examId).eq('cau_hoi_id', questionId);
  }
}
