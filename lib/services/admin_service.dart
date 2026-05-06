// ============================================================
// LAYER: Service
// FILE:  lib/services/admin_service.dart
// ============================================================
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/subject_model.dart';
import '../models/chapter_model.dart';
import 'auth_service.dart';

class AdminService {
  final _db = Supabase.instance.client;

  Future<int> fetchExamCount() async {
    final res = await _db.from('de_thi').select('id');
    return (res as List).length;
  }

  // ==========================================
  // USERS (Người dùng) - Custom Logic
  // ==========================================

  Future<List<UserModel>> fetchUsers() async {
    // 1. Lấy danh sách người dùng
    final usersRes = await _db.from('nguoi_dung').select('id, ho_ten, email, anh_dai_dien, hoat_dong, tao_luc').order('id', ascending: false);
    
    // 2. Lấy danh sách vai trò để map
    final rolesRes = await _db.from('nguoi_dung_co_vai_tro').select('model_id, vai_tro(name)');
    
    // Tạo map để lookup nhanh: model_id -> role_name
    final roleMap = <int, String>{};
    for (var r in (rolesRes as List)) {
      final modelId = r['model_id'] as int;
      final roleName = r['vai_tro']['name'] as String;
      roleMap[modelId] = roleName;
    }

    return (usersRes as List).map((e) {
      final userId = e['id'] as int;
      return UserModel(
        id: userId,
        name: e['ho_ten'] as String,
        email: e['email'] as String,
        role: roleMap[userId] ?? 'student',
        avatarUrl: e['anh_dai_dien'] as String?,
        createdAt: e['tao_luc'] != null ? DateTime.parse(e['tao_luc'] as String) : null,
      );
    }).toList();
  }

  Future<Map<String, int>> fetchSystemStats() async {
    // Sử dụng count exact để lấy số lượng bản ghi chính xác
    final users = await _db.from('nguoi_dung').select('id');
    final subjects = await _db.from('mon_hoc').select('id');
    final exams = await _db.from('de_thi').select('id');
    
    // Đếm trực tiếp từ kết quả
    int totalUsers = (users as List).length;
    int totalSubjects = (subjects as List).length;
    int totalExams = (exams as List).length;
    
    // Đếm trực tiếp từ bảng vai trò
    final roles = await _db.from('nguoi_dung_co_vai_tro').select('model_id, vai_tro(name)');
    int teachers = 0;
    int students = 0;
    for (var r in (roles as List)) {
      final name = r['vai_tro']['name'];
      if (name == 'teacher') teachers++;
      if (name == 'student') students++;
    }

    return {
      'total_users': totalUsers,
      'teachers': teachers,
      'students': students,
      'subjects': totalSubjects,
      'exams': totalExams,
    };
  }

  Future<Map<String, dynamic>> fetchReportStats() async {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfWeek = startOfToday.subtract(Duration(days: now.weekday - 1));

    try {
      // 1. Lấy tất cả lượt thi đã nộp để tính toán
      final res = await _db.from('luot_thi').select('''
        id, diem_so, nop_luc, trang_thai,
        de_thi (
          tieu_de, 
          mon_hoc (ten)
        )
      ''').eq('trang_thai', 'da_nop');

      final List<dynamic> attempts = res as List? ?? [];

      int attemptsToday = 0;
      int attemptsWeek = 0;
      double totalScore = 0;
      int passCount = 0;

      final Map<String, int> subjectAttempts = {};

      for (var a in attempts) {
        final nopLucStr = a['nop_luc'] as String?;
        if (nopLucStr == null) continue;
        
        final nopLuc = DateTime.parse(nopLucStr).toLocal();
        if (nopLuc.isAfter(startOfToday)) attemptsToday++;
        if (nopLuc.isAfter(startOfWeek)) attemptsWeek++;

        final score = (a['diem_so'] as num).toDouble();
        totalScore += score;
        if (score >= 5.0) passCount++; 

        final subjectName = a['de_thi']?['mon_hoc']?['ten'] as String? ?? 'Khác';
        subjectAttempts[subjectName] = (subjectAttempts[subjectName] ?? 0) + 1;
      }

      // 2. Xử lý danh sách môn học phổ biến
      final sortedSubjects = subjectAttempts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      
      final popularSubjects = sortedSubjects.take(4).map((e) => {
        'name': e.key,
        'count': e.value,
        'percent': attempts.isEmpty ? 0 : (e.value / attempts.length * 100).round(),
      }).toList();

      return {
        'today': attemptsToday,
        'week': attemptsWeek,
        'avg_score': attempts.isEmpty ? 0.0 : totalScore / attempts.length,
        'pass_rate': attempts.isEmpty ? 0 : (passCount / attempts.length * 100).round(),
        'popular_subjects': popularSubjects,
      };
    } catch (e) {
      print('Error fetching report stats: $e');
      return {
        'today': 0, 'week': 0, 'avg_score': 0.0, 'pass_rate': 0, 'popular_subjects': [],
      };
    }
  }

  /// Thêm người dùng — tạo cả Auth account + DB record
  /// [password] mật khẩu cho tài khoản mới
  Future<void> addUser(String name, String email, String role, String password) async {
    // Sử dụng AuthService.register() để tạo đầy đủ Auth + DB + vai trò
    final success = await AuthService.registerForAdmin(
      hoTen: name,
      email: email,
      password: password,
      role: role,
    );
    if (!success) {
      throw Exception('Không thể tạo tài khoản. Vui lòng thử lại.');
    }
  }

  Future<void> editUser(int id, String name, String email, String role) async {
    // 1. Update nguoi_dung
    await _db.from('nguoi_dung').update({
      'ho_ten': name,
      'email': email,
      'cap_nhat_luc': DateTime.now().toIso8601String(),
    }).eq('id', id);

    // 2. Clear old role and assign new role
    await _db.from('nguoi_dung_co_vai_tro').delete().eq('model_id', id);
    await _assignRole(id, role);
  }

  Future<void> deleteUser(int id) async {
    // Xóa vai trò trước (foreign key)
    await _db.from('nguoi_dung_co_vai_tro').delete().eq('model_id', id);
    // Xóa người dùng
    await _db.from('nguoi_dung').delete().eq('id', id);
  }

  Future<void> _assignRole(int userId, String roleName) async {
    final roleRes = await _db.from('vai_tro').select('id').eq('name', roleName).maybeSingle();
    if (roleRes != null) {
      final roleId = roleRes['id'] as int;
      await _db.from('nguoi_dung_co_vai_tro').insert({
        'vai_tro_id': roleId,
        'model_type': 'App\\Models\\User', // From original Laravel schema conventions
        'model_id': userId,
      });
    }
  }

  // ==========================================
  // SUBJECTS & CHAPTERS
  // ==========================================

  Future<List<SubjectModel>> fetchSubjects() async {
    // Lấy môn học kèm theo đếm số lượng chương
    final res = await _db.from('mon_hoc').select('*, chuong(count)').order('id');
    
    return (res as List).map((e) {
      // Supabase trả về count trong một List, chúng mang ra ngoài để gán vào Model
      final countList = e['chuong'] as List?;
      final count = (countList != null && countList.isNotEmpty) ? countList[0]['count'] as int : 0;
      
      return SubjectModel.fromJson({
        ...e,
        'so_chuong': count,
        'so_cau_hoi': 0, // Tạm thời để 0, bạn thêm câu hỏi sau nhé
      });
    }).toList();
  }

  Future<void> addSubject(SubjectModel sub) async {
    await _db.from('mon_hoc').insert(sub.toJson());
  }

  Future<void> editSubject(SubjectModel sub) async {
    await _db.from('mon_hoc').update(sub.toJson()).eq('id', sub.id);
  }

  Future<void> deleteSubject(int id) async {
    await _db.from('mon_hoc').delete().eq('id', id);
  }

  Future<List<ChapterModel>> fetchChapters(int monHocId) async {
    final res = await _db.from('chuong').select().eq('mon_hoc_id', monHocId).order('thu_tu');
    return (res as List).map((e) => ChapterModel.fromJson(e)).toList();
  }

  Future<void> addChapter(ChapterModel chap) async {
    await _db.from('chuong').insert(chap.toJson());
  }

  Future<void> editChapter(ChapterModel chap) async {
    await _db.from('chuong').update(chap.toJson()).eq('id', chap.id);
  }

  Future<void> deleteChapter(int id) async {
    await _db.from('chuong').delete().eq('id', id);
  }
}
