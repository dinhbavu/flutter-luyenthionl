import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../config/supabase_config.dart';

class AuthService {
  static final _db = Supabase.instance.client;
  static UserModel? _currentUser;
  static UserModel? get currentUser => _currentUser;
  static void updateCurrentUser(UserModel model) => _currentUser = model;

  // ============================================================
  // ĐĂNG NHẬP
  // ============================================================
  static Future<UserModel?> login(String email, String password) async {
    try {
      final res = await _db.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (res.user == null) return null;
      return _loadProfile(email);
    } on AuthException catch (e) {
      throw Exception(_mapAuthError(e.message));
    }
  }

  // ============================================================
  // ĐĂNG KÝ — Tạo tài khoản rồi sign out, trả về login
  // ============================================================
  static Future<bool> register({
    required String hoTen,
    required String email,
    required String password,
    String role = 'student',
  }) async {
    try {
      // 1. Tạo tài khoản Supabase Auth
      final res = await _db.auth.signUp(email: email, password: password);
      if (res.user == null) throw Exception('Đăng ký thất bại. Vui lòng thử lại.');

      // 2. Thêm vào bảng nguoi_dung
      await _db.from('nguoi_dung').insert({
        'ho_ten':       hoTen,
        'email':        email,
        'mat_khau':     '',   // Supabase Auth quản lý password
        'hoat_dong':    1,
        'tao_luc':      DateTime.now().toIso8601String(),
        'cap_nhat_luc': DateTime.now().toIso8601String(),
      });

      // 3. Lấy id người dùng vừa tạo
      final nguoiDung = await _db
          .from('nguoi_dung')
          .select('id')
          .eq('email', email)
          .single();
      final nguoiDungId = nguoiDung['id'] as int;

      // 4. Gán vai trò (student hoặc teacher)
      final vaiTro = await _db
          .from('vai_tro')
          .select('id')
          .eq('name', role)
          .eq('guard_name', 'web')
          .single();
      final vaiTroId = vaiTro['id'] as int;

      await _db.from('nguoi_dung_co_vai_tro').insert({
        'vai_tro_id':  vaiTroId,
        'model_type':  r'App\Models\User',
        'model_id':    nguoiDungId,
        'tao_luc':     DateTime.now().toIso8601String(),
        'cap_nhat_luc':DateTime.now().toIso8601String(),
      });

      // 5. ĐĂNG XUẤT — để user phải đăng nhập lại
      await _db.auth.signOut();
      _currentUser = null;

      return true; // Đăng ký thành công
    } on AuthException catch (e) {
      throw Exception(_mapAuthError(e.message));
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // ĐĂNG KÝ TỪ ADMIN — Tạo tài khoản mà KHÔNG đăng xuất admin
  // ============================================================
  static Future<bool> registerForAdmin({
    required String hoTen,
    required String email,
    required String password,
    String role = 'student',
  }) async {
    try {
      // 1. Dùng một client tạm để signUp nhằm tránh làm thay đổi session Admin hiện tại
      // Thêm authOptions để dùng flow 'implicit', tránh yêu cầu asyncStorage cho PKCE
      final tempClient = SupabaseClient(
        SupabaseConfig.url, 
        SupabaseConfig.anonKey,
        authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
      );
      
      bool alreadyRegistered = false;
      try {
        // 2. Tạo tài khoản Supabase Auth (Chỉ trên client tạm)
        final res = await tempClient.auth.signUp(email: email, password: password);
        if (res.user == null) throw Exception('Đăng ký thất bại. Vui lòng thử lại.');
      } on AuthException catch (e) {
        // Nếu đã có tài khoản Auth nhưng chưa có trong DB (do xóa bản ghi DB trước đó),
        // thì ta cho phép đi tiếp để tạo lại bản ghi DB.
        if (e.message.contains('User already registered') || e.message.contains('already registered')) {
          alreadyRegistered = true;
          debugPrint('ℹ️ User already exists in Auth, proceeding to sync DB record.');
        } else {
          rethrow;
        }
      }

      // 3. Kiểm tra xem đã có bản ghi trong bảng nguoi_dung chưa
      final existingDbUser = await _db.from('nguoi_dung').select('id').eq('email', email).maybeSingle();
      
      int nguoiDungId;
      if (existingDbUser == null) {
        // 3.1. Thêm vào bảng nguoi_dung (Dùng _db của Admin để có quyền ghi)
        final nguoiDung = await _db.from('nguoi_dung').insert({
          'ho_ten':       hoTen,
          'email':        email,
          'mat_khau':     '',
          'hoat_dong':    1,
          'tao_luc':      DateTime.now().toIso8601String(),
          'cap_nhat_luc': DateTime.now().toIso8601String(),
        }).select('id').single();
        nguoiDungId = nguoiDung['id'] as int;
      } else {
        nguoiDungId = existingDbUser['id'] as int;
        // Cập nhật lại họ tên nếu đã tồn tại
        await _db.from('nguoi_dung').update({
          'ho_ten': hoTen,
          'cap_nhat_luc': DateTime.now().toIso8601String(),
        }).eq('id', nguoiDungId);
      }

      // 4. Lấy vai trò
      final vaiTro = await _db
          .from('vai_tro')
          .select('id')
          .eq('name', role)
          .eq('guard_name', 'web')
          .single();
      final vaiTroId = vaiTro['id'] as int;

      // 5. Kiểm tra và gán vai trò
      final existingRole = await _db.from('nguoi_dung_co_vai_tro')
          .select()
          .eq('model_id', nguoiDungId)
          .eq('vai_tro_id', vaiTroId)
          .maybeSingle();

      if (existingRole == null) {
        // Gán vai trò mới
        await _db.from('nguoi_dung_co_vai_tro').insert({
          'vai_tro_id':  vaiTroId,
          'model_type':  r'App\Models\User',
          'model_id':    nguoiDungId,
          'tao_luc':     DateTime.now().toIso8601String(),
          'cap_nhat_luc':DateTime.now().toIso8601String(),
        });
      }

      return true;
    } on AuthException catch (e) {
      throw Exception(_mapAuthError(e.message));
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // ĐĂNG XUẤT
  // ============================================================
  static Future<void> logout() async {
    await _db.auth.signOut();
    _currentUser = null;
  }

  // ============================================================
  // QUÊN MẬT KHẨU — Gửi email reset password
  // ============================================================
  static Future<void> resetPassword(String email) async {
    try {
      await _db.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw Exception(_mapAuthError(e.message));
    }
  }

  // ============================================================
  // QUÊN MẬT KHẨU — Xác nhận mã OTP
  // ============================================================
  static Future<bool> verifyRecoveryOtp(String email, String otp) async {
    try {
      final res = await _db.auth.verifyOTP(
        type: OtpType.recovery,
        token: otp,
        email: email,
      );
      return res.session != null || res.user != null;
    } on AuthException catch (e) {
      throw Exception(_mapAuthError(e.message));
    }
  }

  // ============================================================
  // QUÊN MẬT KHẨU — Cập nhật mật khẩu mới (Sau khi xác nhận OTP)
  // ============================================================
  static Future<void> updatePassword(String newPassword) async {
    try {
      await _db.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e) {
      throw Exception(_mapAuthError(e.message));
    }
  }

  // ============================================================
  // KHÔI PHỤC SESSION khi mở lại app
  // ============================================================
  static Future<UserModel?> restoreSession() async {
    final session = _db.auth.currentSession;
    if (session == null) return null;
    final email = session.user.email;
    if (email == null) return null;
    try {
      return await _loadProfile(email);
    } catch (_) {
      return null;
    }
  }

  // ============================================================
  // PRIVATE: Lấy thông tin người dùng từ DB
  // ============================================================
  static Future<UserModel?> _loadProfile(String email) async {
    // Tài khoản admin mặc định
    if (email == 'admin@luyenthionl.com') {
      _currentUser = UserModel(
        id: 9999,
        name: 'Admin',
        email: email,
        role: 'admin',
      );
      return _currentUser;
    }

    final data = await _db
        .from('nguoi_dung')
        .select('id, ho_ten, email, hoat_dong')
        .eq('email', email)
        .maybeSingle();

    if (data == null) {
      // Auto-sync: Tài khoản có trên Auth nhưng chưa có trong DB
      try {
        await _db.from('nguoi_dung').insert({
          'ho_ten':       email.split('@')[0],
          'email':        email,
          'mat_khau':     '', 
          'hoat_dong':    1,
          'tao_luc':      DateTime.now().toIso8601String(),
          'cap_nhat_luc': DateTime.now().toIso8601String(),
        });
        
        final nguoiDung = await _db.from('nguoi_dung').select('id').eq('email', email).single();
        final nguoiDungId = nguoiDung['id'] as int;
        
        try {
          final vaiTro = await _db.from('vai_tro').select('id').eq('name', 'student').eq('guard_name', 'web').single();
          final vaiTroId = vaiTro['id'] as int;
          
          await _db.from('nguoi_dung_co_vai_tro').insert({
            'vai_tro_id':  vaiTroId,
            'model_type':  r'App\Models\User',
            'model_id':    nguoiDungId,
            'tao_luc':     DateTime.now().toIso8601String(),
            'cap_nhat_luc':DateTime.now().toIso8601String(),
          });
        } catch (_) {}
        
        return _loadProfile(email);
      } catch (e) {
        _currentUser = UserModel(
          id: DateTime.now().millisecondsSinceEpoch % 100000,
          name: email.split('@')[0],
          email: email,
          role: 'student',
        );
        return _currentUser;
      }
    }

    if ((data['hoat_dong'] as int? ?? 1) == 0) {
      await _db.auth.signOut();
      throw Exception('Tài khoản đã bị khoá. Vui lòng liên hệ quản trị viên.');
    }

    final id = data['id'] as int;
    String role = 'student'; // default fallback

    // Query vai trò — dùng 2 query riêng để tránh lỗi join
    try {
      final roleRows = await _db
          .from('nguoi_dung_co_vai_tro')
          .select('vai_tro_id')
          .eq('model_id', id)
          .eq('model_type', r'App\Models\User');

      if (roleRows.isNotEmpty) {
        final vaiTroId = roleRows.first['vai_tro_id'] as int;
        // Query tên vai trò từ bảng vai_tro
        final vaiTroData = await _db
            .from('vai_tro')
            .select('name')
            .eq('id', vaiTroId)
            .maybeSingle();
        if (vaiTroData != null) {
          role = (vaiTroData['name'] as String?) ?? 'student';
        }
      }
    } catch (_) {
      // Nếu query fail, giữ default student
    }

    _currentUser = UserModel(
      id:    id,
      name:  (data['ho_ten'] as String?) ?? email,
      email: email,
      role:  role,
    );
    return _currentUser;
  }

  // ============================================================
  // Map lỗi tiếng Anh → tiếng Việt
  // ============================================================
  static String _mapAuthError(String msg) {
    if (msg.contains('Invalid login credentials'))
      return 'Email hoặc mật khẩu không đúng!';
    if (msg.contains('User already registered'))
      return 'Email này đã được đăng ký rồi!';
    if (msg.contains('Password should be at least'))
      return 'Mật khẩu phải có ít nhất 6 ký tự!';
    if (msg.contains('Unable to validate email'))
      return 'Email không hợp lệ!';
    if (msg.contains('Email not confirmed'))
      return 'Vui lòng xác nhận email trước khi đăng nhập!';
    return msg;
  }
}
