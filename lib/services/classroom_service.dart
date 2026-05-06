import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/classroom_model.dart';

class ClassroomService {
  static final _db = Supabase.instance.client;

  // --- HỌC SINH ---
  static Future<List<ClassroomModel>> getMyClassrooms(int studentId) async {
    final response = await _db
        .from('lop_hoc')
        .select('''
          *,
          nguoi_dung!inner (ho_ten),
          lop_hoc_hoc_sinh!inner (hoc_sinh_id)
        ''')
        .eq('hoat_dong', 1)
        .eq('lop_hoc_hoc_sinh.hoc_sinh_id', studentId)
        .order('id', ascending: false);

    // Xử lý đếm rẽ nhánh vì Supabase đôi khi khó đếm cùng inner join
    List<ClassroomModel> list = [];
    for (var row in response) {
      final hsCount = await _db.from('lop_hoc_hoc_sinh').select('id').eq('lop_hoc_id', row['id']).count(CountOption.exact);
      final dtCount = await _db.from('lop_hoc_de_thi').select('id').eq('lop_hoc_id', row['id']).count(CountOption.exact);
      row['lop_hoc_hoc_sinh'] = [{'count': hsCount.count}];
      row['lop_hoc_de_thi'] = [{'count': dtCount.count}];
      list.add(ClassroomModel.fromJson(row));
    }
    return list;
  }

  static Future<void> joinClassroom(String code, int studentId) async {
    final lopHoc = await _db
        .from('lop_hoc')
        .select('id, hoat_dong')
        .ilike('ma_lop', code.trim())
        .maybeSingle();

    if (lopHoc == null) throw Exception('Không tìm thấy lớp học với mã này!');
    if (lopHoc['hoat_dong'] == 0) throw Exception('Lớp học này đã bị đóng!');

    final exists = await _db
        .from('lop_hoc_hoc_sinh')
        .select('id')
        .eq('lop_hoc_id', lopHoc['id'])
        .eq('hoc_sinh_id', studentId)
        .maybeSingle();

    if (exists != null) throw Exception('Bạn đã tham gia lớp học này rồi!');

    await _db.from('lop_hoc_hoc_sinh').insert({
      'lop_hoc_id': lopHoc['id'],
      'hoc_sinh_id': studentId,
      'tham_gia_luc': DateTime.now().toIso8601String(),
    });
  }

  // --- GIÁO VIÊN ---
  static Future<List<ClassroomModel>> getTeacherClassrooms(int teacherId) async {
    final response = await _db
        .from('lop_hoc')
        .select('''
          *,
          nguoi_dung:giao_vien_id (ho_ten),
          lop_hoc_hoc_sinh(count),
          lop_hoc_de_thi(count)
        ''')
        .eq('giao_vien_id', teacherId)
        .order('id', ascending: false);

    return (response as List).map((e) => ClassroomModel.fromJson(e)).toList();
  }

  static Future<void> createClassroom(String tenLop, String? moTa, int teacherId) async {
    final String maLop = _generateCode();
    await _db.from('lop_hoc').insert({
      'ten_lop': tenLop,
      'ma_lop': maLop,
      'giao_vien_id': teacherId,
      'mo_ta': moTa,
      'hoat_dong': 1,
      'tao_luc': DateTime.now().toIso8601String(),
      'cap_nhat_luc': DateTime.now().toIso8601String(),
    });
  }

  static Future<void> updateClassroom(int id, String tenLop, String? moTa, int hoatDong) async {
    await _db.from('lop_hoc').update({
      'ten_lop': tenLop,
      'mo_ta': moTa,
      'hoat_dong': hoatDong,
      'cap_nhat_luc': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  static Future<void> deleteClassroom(int id) async {
    // 1. Xóa các liên kết học sinh - lớp học
    await _db.from('lop_hoc_hoc_sinh').delete().eq('lop_hoc_id', id);
    // 2. Xóa các liên kết đề thi - lớp học
    await _db.from('lop_hoc_de_thi').delete().eq('lop_hoc_id', id);
    // 3. Xóa lớp học
    await _db.from('lop_hoc').delete().eq('id', id);
  }

  static Future<List<Map<String, dynamic>>> getStudentsInClassroom(int id) async {
    final response = await _db.from('lop_hoc_hoc_sinh')
        .select('*, nguoi_dung!inner(id, ho_ten, email, anh_dai_dien)')
        .eq('lop_hoc_id', id)
        .order('tham_gia_luc', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<List<Map<String, dynamic>>> getExamsInClassroom(int id) async {
    final response = await _db.from('lop_hoc_de_thi')
        .select('*, de_thi!inner(id, tieu_de, thoi_gian, so_cau_hoi, diem_dat)')
        .eq('lop_hoc_id', id)
        .order('them_luc', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> removeStudentFromClassroom(int classId, int studentId) async {
    await _db.from('lop_hoc_hoc_sinh').delete().eq('lop_hoc_id', classId).eq('hoc_sinh_id', studentId);
  }

  static Future<void> removeExamFromClassroom(int classId, int examId) async {
    await _db.from('lop_hoc_de_thi').delete().eq('lop_hoc_id', classId).eq('de_thi_id', examId);
  }

  static Future<void> assignExamToClassroom(int classId, int examId) async {
    await _db.from('lop_hoc_de_thi').insert({
      'lop_hoc_id': classId,
      'de_thi_id': examId,
      'them_luc': DateTime.now().toIso8601String(),
    });
  }

  // --- HELPER ---
  static String _generateCode() {
    final base = DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase();
    // Đảm bảo đủ dài, lấy 6 ký tự cuối
    final padded = base.padLeft(12, '0');
    return padded.substring(padded.length - 6);
  }
}
