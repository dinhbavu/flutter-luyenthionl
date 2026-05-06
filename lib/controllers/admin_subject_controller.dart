import 'package:flutter/material.dart';
import '../models/subject_model.dart';
import '../models/chapter_model.dart';
import '../services/admin_service.dart';

class AdminSubjectController extends ChangeNotifier {
  final AdminService _service = AdminService();

  bool _loading = false;
  bool get loading => _loading;

  List<SubjectModel> subjects = [];
  Map<int, List<ChapterModel>> chaptersBySubject = {};

  Future<void> loadSubjects() async {
    _loading = true;
    notifyListeners();

    try {
      subjects = await _service.fetchSubjects();
      // Optionally load chapters for all subjects or on demand
      // For now we just load subjects
    } catch (e) {
      debugPrint('Error loading subjects: $e');
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> addSubject(String ten, String? moTa) async {
    _loading = true;
    notifyListeners();
    try {
      final newSub = SubjectModel(id: 0, ten: ten, moTa: moTa);
      await _service.addSubject(newSub);
      await loadSubjects();
    } catch (e) {
      debugPrint('Error adding subject: $e');
    }
  }

  Future<void> editSubject(int id, String ten, String? moTa) async {
    _loading = true;
    notifyListeners();
    try {
      final sub = SubjectModel(id: id, ten: ten, moTa: moTa);
      await _service.editSubject(sub);
      await loadSubjects();
    } catch (e) {
      debugPrint('Error editing subject: $e');
    }
  }

  Future<void> deleteSubject(int id) async {
    _loading = true;
    notifyListeners();
    try {
      await _service.deleteSubject(id);
      await loadSubjects();
    } catch (e) {
      debugPrint('Error deleting subject: $e');
    }
  }

  // --- Chapters ---
  Future<void> loadChapters(int subjectId) async {
    try {
      final chaps = await _service.fetchChapters(subjectId);
      chaptersBySubject[subjectId] = chaps;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading chapters: $e');
    }
  }

  Future<void> addChapter(int subjectId, String tieuDe, String? moTa) async {
    try {
      final chap = ChapterModel(id: 0, monHocId: subjectId, tieuDe: tieuDe, moTa: moTa);
      await _service.addChapter(chap);
      await loadChapters(subjectId);
      await loadSubjects();
    } catch (e) {
      debugPrint('Error adding chapter: $e');
    }
  }

  Future<void> editChapter(int id, int subjectId, String tieuDe, String? moTa) async {
    try {
      final chap = ChapterModel(id: id, monHocId: subjectId, tieuDe: tieuDe, moTa: moTa);
      await _service.editChapter(chap);
      await loadChapters(subjectId);
      await loadSubjects();
    } catch (e) {
      debugPrint('Error editing chapter: $e');
    }
  }

  Future<void> deleteChapter(int id, int subjectId) async {
    try {
      await _service.deleteChapter(id);
      await loadChapters(subjectId);
      await loadSubjects();
    } catch (e) {
      debugPrint('Error deleting chapter: $e');
    }
  }
}
