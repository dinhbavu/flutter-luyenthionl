// ============================================================
// LAYER: Model (DBA — Data / Business Access Layer)
// FILE:  lib/models/user_model.dart
// Đại diện bảng `users` trong CSDL
// ============================================================

class UserModel {
  final int    id;
  final String name;
  final String email;
  final String role;   // 'student' | 'teacher' | 'admin'
  final String? avatarUrl;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id:        json['id'] as int,
    name:      json['name'] as String,
    email:     json['email'] as String,
    role:      json['role'] as String,
    avatarUrl: json['avatar_url'] as String?,
    createdAt: json['tao_luc'] != null ? DateTime.parse(json['tao_luc'] as String) : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'email': email,
    'role': role, 'avatar_url': avatarUrl,
  };

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  bool get isAdmin   => role == 'admin';
  bool get isTeacher => role == 'teacher';
  bool get isStudent => role == 'student';

  UserModel copyWith({String? name, String? email, String? role, String? avatarUrl}) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
