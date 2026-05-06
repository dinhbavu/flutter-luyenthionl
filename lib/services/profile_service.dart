import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  static final _db = Supabase.instance.client;

  static Future<void> updateProfile(int userId, String name) async {
    await _db.from('nguoi_dung').update({
      'ho_ten': name,
      'cap_nhat_luc': DateTime.now().toIso8601String(),
    }).eq('id', userId);
    
    // Auth metadata
    final user = _db.auth.currentUser;
    if (user != null) {
      await _db.auth.updateUser(UserAttributes(data: {'ho_ten': name}));
    }
  }

  static Future<void> changePassword(String newPassword) async {
    await _db.auth.updateUser(UserAttributes(password: newPassword));
  }
}
