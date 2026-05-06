import 'package:flutter/material.dart';
import '../models/exam_model.dart';
import '../models/classroom_model.dart';
import '../models/exam_result_model.dart';
import '../services/classroom_service.dart';
import '../services/exam_service.dart';
import '../services/auth_service.dart';

class StudentController extends ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  // --- Dashboard stats ---
  int    tongLuotThi   = 0;
  int    tongDat       = 0;
  double diemTrungBinh = 0.0;
  int    soLopHoc      = 0;

  // --- Danh sách ---
  List<ClassroomModel> lopHocList = [];
  List<ExamModel>      examList   = [];
  List<ExamResultModel> historyList = [];
  List<Map<String, dynamic>> leaderboardList = [];

  Future<void> loadDashboard() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    
    _loading = true;
    notifyListeners();

    try {
      lopHocList = await ClassroomService.getMyClassrooms(user.id);
      examList = await ExamService.getStudentExams(user.id);
      historyList = await ExamService.getStudentHistory(user.id);
      
      _updateStats();
    } catch (e) {
      debugPrint('Error loading student dashboard: $e');
    }

    _loading = false;
    notifyListeners();
  }

  void _updateStats() {
    soLopHoc = lopHocList.length;
    tongLuotThi = historyList.length;
    tongDat = historyList.where((h) => h.trangThai == 'da_nop' && h.tongCau > 0 && (h.soCauDung / h.tongCau) >= 0.5).length; 
    
    double totalScore = 0;
    int validExams = 0;
    for(var h in historyList) {
      if (h.trangThai == 'da_nop') {
        totalScore += h.diemSo;
        validExams++;
      }
    }
    diemTrungBinh = validExams > 0 ? (totalScore / validExams) : 0.0;
  }

  Future<void> joinClassroom(String code) async {
    final user = AuthService.currentUser;
    if (user == null) return;
    
    // will throw Exception to show in UI if code is invalid
    await ClassroomService.joinClassroom(code, user.id);
    
    // if success, reload
    lopHocList = await ClassroomService.getMyClassrooms(user.id);
    _updateStats();
    notifyListeners();
  }

  Future<void> leaveClassroom(int classId) async {
    final user = AuthService.currentUser;
    if (user == null) return;

    await ClassroomService.removeStudentFromClassroom(classId, user.id);
    
    // nếu thành công, tải lại danh sách
    lopHocList = await ClassroomService.getMyClassrooms(user.id);
    _updateStats();
    notifyListeners();
  }

  Future<void> loadLeaderboard() async {
    _loading = true;
    notifyListeners();

    try {
      leaderboardList = await ExamService.getLeaderboard();
    } catch (e) {
      debugPrint('Error loading leaderboard: $e');
    }

    _loading = false;
    notifyListeners();
  }
}
