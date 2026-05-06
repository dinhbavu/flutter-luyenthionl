// ============================================================
// LAYER: Model (DBA)
// FILE:  lib/models/classroom_model.dart
// Đại diện bảng `lop_hoc`
// ============================================================

class ClassroomModel {
  final int    id;
  final String tenLop;
  final String maLop;
  final String giaoVienName;
  final int    soHocSinh;
  final int    soDeThis;
  final String? moTa;
  final int    hoatDong;

  const ClassroomModel({
    required this.id,
    required this.tenLop,
    required this.maLop,
    required this.giaoVienName,
    required this.soHocSinh,
    required this.soDeThis,
    this.moTa,
    this.hoatDong = 1,
  });

  factory ClassroomModel.fromJson(Map<String, dynamic> json) => ClassroomModel(
    id:           json['id'] as int,
    tenLop:       json['ten_lop'] as String,
    maLop:        json['ma_lop'] as String,
    giaoVienName: json['nguoi_dung'] != null ? json['nguoi_dung']['ho_ten'] as String : (json['giao_vien_name'] as String? ?? 'N/A'),
    soHocSinh:    json['so_hoc_sinh'] as int? ?? (json['lop_hoc_hoc_sinh'] is List && json['lop_hoc_hoc_sinh'].isNotEmpty ? json['lop_hoc_hoc_sinh'][0]['count'] as int? ?? 0 : 0),
    soDeThis:     json['so_de_this'] as int? ?? (json['lop_hoc_de_thi'] is List && json['lop_hoc_de_thi'].isNotEmpty ? json['lop_hoc_de_thi'][0]['count'] as int? ?? 0 : 0),
    moTa:         json['mo_ta'] as String?,
    hoatDong:     json['hoat_dong'] as int? ?? 1,
  );
}
