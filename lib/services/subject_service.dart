import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/subject_model.dart';
import '../models/chapter_model.dart';

class SubjectService {
  static final _db = Supabase.instance.client;

  // ==========================================
  // SUBJECTS (Môn học)
  // ==========================================
  
  static Future<List<SubjectModel>> fetchSubjects() async {
    final res = await _db.from('mon_hoc').select('*, chuong(id, cau_hoi(count))').order('id');
    return res.map((e) {
      final chuongList = e['chuong'] as List? ?? [];
      int cauHoiCount = 0;
      for (var c in chuongList) {
        final countArray = c['cau_hoi'] as List?;
        if (countArray != null && countArray.isNotEmpty) {
          cauHoiCount += (countArray.first['count'] as int? ?? 0);
        }
      }
      return SubjectModel(
        id: e['id'] as int,
        ten: e['ten'] as String,
        moTa: e['mo_ta'] as String?,
        hinhAnh: e['hinh_anh'] as String?,
        hoatDong: e['hoat_dong'] as int? ?? 1,
        soChuong: chuongList.length,
        soCauHoi: cauHoiCount,
      );
    }).toList();
  }

  static Future<void> addSubject(SubjectModel subject) async {
    await _db.from('mon_hoc').insert(subject.toJson());
  }

  static Future<void> editSubject(SubjectModel subject) async {
    await _db.from('mon_hoc').update(subject.toJson()).eq('id', subject.id);
  }

  static Future<void> deleteSubject(int id) async {
    // 1. Dọn dẹp Đề thi liên quan (de_thi)
    final exams = await _db.from('de_thi').select('id').eq('mon_hoc_id', id);
    if (exams.isNotEmpty) {
      final examIds = (exams as List).map((e) => e['id'] as int).toList();

      // a. Xóa các liên kết lớp học - đề thi
      await _db.from('lop_hoc_de_thi').delete().inFilter('de_thi_id', examIds);
      // b. Xóa các liên kết đề thi - câu hỏi
      await _db.from('de_thi_cau_hoi').delete().inFilter('de_thi_id', examIds);
      
      // c. Xóa kết quả thi (luot_thi)
      final luotThis = await _db.from('luot_thi').select('id').inFilter('de_thi_id', examIds);
      if (luotThis.isNotEmpty) {
        final attemptIds = (luotThis as List).map((l) => l['id'] as int).toList();
        // Xóa chi tiết các câu trả lời
        await _db.from('chon_dap_an').delete().inFilter('luot_thi_id', attemptIds);
        // Xóa các bản ghi lượt thi
        await _db.from('luot_thi').delete().inFilter('id', attemptIds);
      }
      
      // d. Xóa các đề thi
      await _db.from('de_thi').delete().inFilter('id', examIds);
    }

    // 2. Dọn dẹp Chương & Câu hỏi (chuong -> cau_hoi)
    final chuongs = await _db.from('chuong').select('id').eq('mon_hoc_id', id);
    if (chuongs.isNotEmpty) {
      final chuongIds = (chuongs as List).map((c) => c['id'] as int).toList();
      
      final cauHois = await _db.from('cau_hoi').select('id').inFilter('chuong_id', chuongIds);
      if (cauHois.isNotEmpty) {
        final qIds = (cauHois as List).map((q) => q['id'] as int).toList();
        // Xóa đáp án chi tiết
        await _db.from('dap_an').delete().inFilter('cau_hoi_id', qIds);
        // Xóa liên kết đề thi
        await _db.from('de_thi_cau_hoi').delete().inFilter('cau_hoi_id', qIds);
        // Xóa câu hỏi
        await _db.from('cau_hoi').delete().inFilter('id', qIds);
      }
      
      // Xóa các chương
      await _db.from('chuong').delete().inFilter('id', chuongIds);
    }

    // 3. Xóa chính môn học
    await _db.from('mon_hoc').delete().eq('id', id);
  }

  // ==========================================
  // CHAPTERS (Chương)
  // ==========================================

  static Future<List<ChapterModel>> fetchChapters(int subjectId) async {
    final res = await _db.from('chuong').select('*, cau_hoi(count)').eq('mon_hoc_id', subjectId).order('thu_tu');
    return res.map((e) {
      final cauHoiCount = (e['cau_hoi'] as List?)?.first['count'] as int? ?? 0;
      return ChapterModel(
        id: e['id'] as int,
        monHocId: e['mon_hoc_id'] as int,
        tieuDe: e['tieu_de'] as String,
        moTa: e['mo_ta'] as String?,
        thuTu: e['thu_tu'] as int? ?? 0,
        soCauHoi: cauHoiCount,
      );
    }).toList();
  }

  static Future<void> addChapter(ChapterModel chapter) async {
    await _db.from('chuong').insert(chapter.toJson());
  }

  static Future<void> editChapter(ChapterModel chapter) async {
    await _db.from('chuong').update(chapter.toJson()).eq('id', chapter.id);
  }

  static Future<void> deleteChapter(int id) async {
    await _db.from('chuong').delete().eq('id', id);
  }
}
