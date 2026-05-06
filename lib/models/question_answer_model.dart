// ============================================================
// LAYER: Model (DBA)
// FILE:  lib/models/question_answer_model.dart
// Đại diện bảng `chon_dap_an`
// ============================================================

class QuestionAnswerModel {
  final int id;
  final int luotThiId;
  final int cauHoiId;
  final int? dapAnId; // dap_an selected
  final bool laDung;

  const QuestionAnswerModel({
    required this.id,
    required this.luotThiId,
    required this.cauHoiId,
    this.dapAnId,
    required this.laDung,
  });

  factory QuestionAnswerModel.fromJson(Map<String, dynamic> json) => QuestionAnswerModel(
    id: json['id'] as int,
    luotThiId: json['luot_thi_id'] as int,
    cauHoiId: json['cau_hoi_id'] as int,
    dapAnId: json['dap_an_id'] as int?,
    laDung: ((json['la_dung'] as int?) ?? 0) == 1,
  );
}
