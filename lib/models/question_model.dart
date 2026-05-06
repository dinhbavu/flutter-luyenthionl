// ============================================================
// LAYER: Model (DBA)
// FILE:  lib/models/question_model.dart
// Đại diện bảng `cau_hoi` và `dap_an`
// ============================================================

class AnswerModel {
  final int id;
  final int cauHoiId;
  final String noiDung;
  final bool laDung;

  const AnswerModel({
    required this.id,
    required this.cauHoiId,
    required this.noiDung,
    required this.laDung,
  });

  factory AnswerModel.fromJson(Map<String, dynamic> json) => AnswerModel(
    id: json['id'] as int,
    cauHoiId: json['cau_hoi_id'] as int,
    noiDung: json['noi_dung'] as String,
    laDung: ((json['la_dung'] as int?) ?? 0) == 1,
  );
}

class QuestionModel {
  final int id;
  final int? chuongId;
  final String noiDung;
  final String? hinhAnh;
  final int doKho;
  final String? giaiThich;
  final String nguon;
  final int taoBoi;
  final List<AnswerModel> dapAns;

  const QuestionModel({
    required this.id,
    this.chuongId,
    required this.noiDung,
    this.hinhAnh,
    required this.doKho,
    this.giaiThich,
    required this.nguon,
    required this.taoBoi,
    this.dapAns = const [],
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    var list = json['dap_an'] as List?;
    List<AnswerModel> answers = list != null 
        ? list.map((i) => AnswerModel.fromJson(i)).toList() 
        : [];

    return QuestionModel(
      id: json['id'] as int,
      chuongId: json['chuong_id'] as int?,
      noiDung: json['noi_dung'] as String,
      hinhAnh: json['hinh_anh'] as String?,
      doKho: json['do_kho'] as int? ?? 1,
      giaiThich: json['giai_thich'] as String?,
      nguon: json['nguon'] as String? ?? 'tu_nhap',
      taoBoi: json['tao_boi'] as int? ?? 0,
      dapAns: answers,
    );
  }
}
