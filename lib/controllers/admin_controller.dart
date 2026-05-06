import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/subject_model.dart';
import '../services/admin_service.dart';
import '../services/subject_service.dart';

class AdminController extends ChangeNotifier {
  final AdminService _service = AdminService();

  bool _loading = false;
  bool _initialized = false;
  bool get loading => _loading;

  String _errorMsg = '';
  String get errorMsg => _errorMsg;

  int tongNguoiDung  = 0;
  int tongGiaoVien   = 0;
  int tongHocSinh    = 0;
  int tongMonHoc     = 0;
  int tongDeThi      = 0;

  List<SubjectModel> subjectList = [];

  List<UserModel> userList = [];

  Map<String, dynamic> reportStats = {
    'today': 0, 'week': 0, 'avg_score': 0.0, 'pass_rate': 0,
  };
  List<dynamic> popularSubjects = [];

  Future<void> loadDashboard({bool force = false}) async {
    if (_initialized && !force) return;
    _loading = true;
    notifyListeners();

    try {
      // 1. Tải danh sách người dùng và môn học
      userList = await _service.fetchUsers();
      subjectList = await SubjectService.fetchSubjects();
      
      // 2. Tải thống kê hệ thống (Đếm trực tiếp từ DB cho chính xác)
      final stats = await _service.fetchSystemStats();
      tongNguoiDung = stats['total_users'] ?? 0;
      tongGiaoVien  = stats['teachers'] ?? 0;
      tongHocSinh   = stats['students'] ?? 0;
      tongMonHoc    = stats['subjects'] ?? 0;
      tongDeThi     = stats['exams'] ?? 0;

      _initialized = true;
    } catch (e) {
      debugPrint('Error loading dashboard: $e');
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> loadReports() async {
    _loading = true;
    notifyListeners();
    try {
      final data = await _service.fetchReportStats();
      reportStats = data;
      popularSubjects = data['popular_subjects'] ?? [];
    } catch (e) {
      debugPrint('Error loading reports: $e');
    }
    _loading = false;
    notifyListeners();
  }

  /// Thêm người dùng — trả về null nếu thành công, hoặc String lỗi
  Future<String?> addUser(String name, String email, String role, String password) async {
    _loading = true;
    _errorMsg = '';
    notifyListeners();
    try {
      await _service.addUser(name, email, role, password);
      await loadDashboard(force: true);
      return null; // Thành công
    } catch (e) {
      _errorMsg = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return _errorMsg;
    }
  }

  /// Sửa người dùng — trả về null nếu thành công, hoặc String lỗi
  Future<String?> editUser(int id, String name, String email, String role) async {
    _loading = true;
    _errorMsg = '';
    notifyListeners();
    try {
      await _service.editUser(id, name, email, role);
      await loadDashboard(force: true);
      return null; // Thành công
    } catch (e) {
      _errorMsg = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return _errorMsg;
    }
  }

  /// Xóa người dùng — trả về null nếu thành công, hoặc String lỗi
  Future<String?> deleteUser(int id) async {
    _loading = true;
    _errorMsg = '';
    notifyListeners();
    try {
      await _service.deleteUser(id);
      await loadDashboard(force: true);
      return null; // Thành công
    } catch (e) {
      _errorMsg = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return _errorMsg;
    }
  }
}
