import 'package:flutter/material.dart';
import '../models/exam_model.dart';
import '../models/classroom_model.dart';
import '../models/question_model.dart';
import '../models/subject_model.dart';
import '../services/classroom_service.dart';
import '../services/exam_service.dart';
import '../services/question_service.dart';
import '../services/auth_service.dart';
import '../services/subject_service.dart';

class TeacherController extends ChangeNotifier {

  bool _loading = false;
  bool get loading => _loading;
  int? get userId => AuthService.currentUser?.id;

  int soLopHoc    = 0;
  int soDeThis    = 0;
  int soHocSinh   = 0;
  int soLuotThi   = 0;
  int soCauHoi    = 0;
  double diemTBHocSinh = 0.0;

  List<ClassroomModel> lopHocList = [];
  List<ExamModel>      examList   = [];
  List<QuestionModel>  questionList = [];
  List<SubjectModel>   subjectList = [];
  
  bool _showClassroomSuccess = false;
  bool get showClassroomSuccess => _showClassroomSuccess;

  String? _error;
  String? get error => _error;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void hideClassroomSuccess() {
    _showClassroomSuccess = false;
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    final user = AuthService.currentUser;
    if (user == null) return;

    _loading = true;
    notifyListeners();

    try {
      lopHocList = await ClassroomService.getTeacherClassrooms(user.id);
      examList = await ExamService.getTeacherExams(user.id);
      questionList = await QuestionService.getTeacherQuestions(user.id);
      subjectList = await SubjectService.fetchSubjects();
      _updateStats();
    } catch (e) {
      debugPrint('Error loading teacher dashboard: $e');
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> loadSubjects() async {
    _loading = true;
    notifyListeners();
    try {
      subjectList = await SubjectService.fetchSubjects();
    } catch (e) {
      debugPrint('Error loading subjects: $e');
    }
    _loading = false;
    notifyListeners();
  }

  void _updateStats() {
    soLopHoc  = lopHocList.length;
    soDeThis  = examList.length;
    soHocSinh = lopHocList.fold(0, (sum, item) => sum + item.soHocSinh);
    soCauHoi  = questionList.length;

    int totalAttempts = 0;
    double totalScore = 0;

    for (var m in examList) {
      totalAttempts += m.soLuotThi;
      if (m.soLuotThi > 0) {
        totalScore += (m.diemTB * m.soLuotThi);
      }
    }

    soLuotThi = totalAttempts;
    diemTBHocSinh = totalAttempts > 0 ? (totalScore / totalAttempts) : 0.0;
  }

  Future<void> createClassroom(String name, String? desc) async {
    final user = AuthService.currentUser;
    if (user == null) return;
    
    await ClassroomService.createClassroom(name, desc, user.id);
    
    _showClassroomSuccess = true;
    // reload list
    lopHocList = await ClassroomService.getTeacherClassrooms(user.id);
    _updateStats();
    notifyListeners();
  }

  Future<void> editClassroom(int id, String name, String? desc, int active) async {
    await ClassroomService.updateClassroom(id, name, desc, active);
    
    // reload list
    final user = AuthService.currentUser;
    if (user != null) {
      lopHocList = await ClassroomService.getTeacherClassrooms(user.id);
      _updateStats();
    }
    notifyListeners();
  }

  Future<void> deleteClassroom(int id) async {
    _error = null;
    try {
      await ClassroomService.deleteClassroom(id);
      lopHocList.removeWhere((l) => l.id == id);
      _updateStats();
    } catch (e) {
      _error = 'Không thể xóa lớp học: $e';
    }
    notifyListeners();
  }

  Future<void> createExam(Map<String, dynamic> data) async {
    final user = AuthService.currentUser;
    if (user == null) return;
    
    data['tao_boi'] = user.id;
    await ExamService.createExam(data);
    
    // reload list
    examList = await ExamService.getTeacherExams(user.id);
    _updateStats();
    notifyListeners();
  }

  Future<void> deleteExam(int id) async {
    _error = null;
    try {
      await ExamService.deleteExam(id);
      examList.removeWhere((e) => e.id == id);
      _updateStats();
    } catch (e) {
      _error = 'Không thể xóa đề thi: $e';
    }
    notifyListeners();
  }

  Future<void> assignExamToClassroom(int classId, int examId) async {
    _error = null;
    try {
      await ClassroomService.assignExamToClassroom(classId, examId);
    } catch (e) {
      _error = 'Không thể gán đề thi: $e';
    }
    notifyListeners();
  }

  // --- Subject logic ---
  Future<void> addSubject(String ten, String? moTa, int hoatDong) async {
    final sub = SubjectModel(id: 0, ten: ten, moTa: moTa, hoatDong: hoatDong);
    await SubjectService.addSubject(sub);
    await loadSubjects();
  }

  Future<void> editSubject(int id, String ten, String? moTa, int hoatDong) async {
    final sub = SubjectModel(id: id, ten: ten, moTa: moTa, hoatDong: hoatDong);
    await SubjectService.editSubject(sub);
    await loadSubjects();
  }

  Future<void> deleteSubject(int id) async {
    _error = null;
    try {
      await SubjectService.deleteSubject(id);
      await loadSubjects();
    } catch (e) {
      _error = 'Không thể xóa môn học: $e';
    }
    notifyListeners();
  }
}
