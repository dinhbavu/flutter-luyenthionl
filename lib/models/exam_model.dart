// ============================================================
// LAYER: Model (DBA)
// FILE:  lib/models/exam_model.dart
// Đại diện bảng `de_thi`
// ============================================================

class ExamModel {
  final int    id;
  final String tieuDe;
  final int    monHocId;
  final String? monHoc;    // Joined from mon_hoc(ten)
  final int    taoBoi;
  final String? moTa;
  final int    thoiGian;
  final int    soCauHoi;
  final int    diemDat;
  final int    soLanThi;
  final String loai;       // ngau_nhien, ...
  final String trangThai;  // dang_mo, nhap, da_dong
  final String? moLuc;
  final String? dongLuc;
  final bool   xaoTronCauHoi;
  final bool   xaoTronDapAn;
  final bool   hienKetQuaNgay;
  final int    soCauDe;
  final int    soCauTB;
  final int    soCauKho;
  
  // Virtual / Aggregated fields
  final int    soLuotThi;
  final double diemTB;

  bool get daMo => trangThai == 'dang_mo';

  const ExamModel({
    required this.id,
    required this.tieuDe,
    required this.monHocId,
    this.monHoc,
    required this.taoBoi,
    this.moTa,
    required this.thoiGian,
    required this.soCauHoi,
    required this.diemDat,
    required this.soLanThi,
    required this.loai,
    required this.trangThai,
    this.moLuc,
    this.dongLuc,
    this.xaoTronCauHoi = true,
    this.xaoTronDapAn = true,
    this.hienKetQuaNgay = true,
    this.soCauDe = 5,
    this.soCauTB = 10,
    this.soCauKho = 5,
    this.soLuotThi = 0,
    this.diemTB = 0.0,
  });

  factory ExamModel.fromJson(Map<String, dynamic> json) => ExamModel(
    id:              json['id'] as int,
    tieuDe:          json['tieu_de'] as String,
    monHocId:        json['mon_hoc_id'] as int? ?? 0,
    monHoc:          json['mon_hoc'] != null ? 
                       (json['mon_hoc'] is String ? json['mon_hoc'] as String : json['mon_hoc']['ten'] as String?) 
                     : null,
    taoBoi:          json['tao_boi'] as int? ?? 0,
    moTa:            json['mo_ta'] as String?,
    thoiGian:        json['thoi_gian'] as int? ?? 60,
    soCauHoi:        json['so_cau_hoi'] as int? ?? 20,
    diemDat:         json['diem_dat'] as int? ?? 50,
    soLanThi:        json['so_lan_thi'] as int? ?? 0,
    loai:            json['loai'] as String? ?? 'ngau_nhien',
    trangThai:       json['trang_thai'] as String? ?? 'nhap',
    moLuc:           json['mo_luc'] as String?,
    dongLuc:         json['dong_luc'] as String?,
    xaoTronCauHoi:   (json['xao_tron_cau_hoi'] as num?)?.toInt() == 1,
    xaoTronDapAn:    (json['xao_tron_dap_an'] as num?)?.toInt() == 1,
    hienKetQuaNgay:  (json['hien_ket_qua_ngay'] as num?)?.toInt() == 1,
    soCauDe:         json['so_cau_de'] as int? ?? 5,
    soCauTB:         json['so_cau_tb'] as int? ?? 10,
    soCauKho:        json['so_cau_kho'] as int? ?? 5,
    soLuotThi:       json['so_luot_thi'] as int? ?? (json['luot_thi'] is List && json['luot_thi'].isNotEmpty ? json['luot_thi'][0]['count'] as int? ?? 0 : 0),
    diemTB:          (json['diem_tb'] as num?)?.toDouble() ?? 0.0,
  );
}
