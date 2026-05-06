// ============================================================
// LAYER: Model (DBA)
// FILE:  lib/models/exam_result_model.dart
// Đại diện bảng `luot_thi`
// ============================================================

class ExamResultModel {
  final int id;
  final int deThiId;
  final int nguoiDungId;
  final double diemSo;
  final int soCauDung;
  final int tongCau;
  final String trangThai; // dang_lam, da_nop, het_gio
  final DateTime? batDauLuc;
  final DateTime? nopLuc;
  final int thoiGianLam; // giay
  
  final String? tenDeThi;
  
  const ExamResultModel({
    required this.id,
    required this.deThiId,
    required this.nguoiDungId,
    required this.diemSo,
    required this.soCauDung,
    required this.tongCau,
    required this.trangThai,
    this.batDauLuc,
    this.nopLuc,
    required this.thoiGianLam,
    this.tenDeThi,
  });

  factory ExamResultModel.fromJson(Map<String, dynamic> json) => ExamResultModel(
    id: json['id'] as int,
    deThiId: json['de_thi_id'] as int,
    nguoiDungId: json['nguoi_dung_id'] as int,
    diemSo: (json['diem_so'] as num?)?.toDouble() ?? 0.0,
    soCauDung: json['so_cau_dung'] as int? ?? 0,
    tongCau: json['tong_cau'] as int? ?? 0,
    trangThai: json['trang_thai'] as String? ?? 'dang_lam',
    batDauLuc: json['bat_dau_luc'] != null ? DateTime.parse(json['bat_dau_luc']) : null,
    nopLuc: json['nop_luc'] != null ? DateTime.parse(json['nop_luc']) : null,
    thoiGianLam: json['thoi_gian_lam'] as int? ?? 0,
    tenDeThi: json['de_thi'] != null ? json['de_thi']['tieu_de'] as String? : null,
  );
}
