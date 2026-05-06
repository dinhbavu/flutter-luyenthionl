class ChapterModel {
  final int id;
  final int monHocId;
  final String tieuDe;
  final String? moTa;
  final int thuTu;
  final int soCauHoi; // Aggregated count

  const ChapterModel({
    required this.id,
    required this.monHocId,
    required this.tieuDe,
    this.moTa,
    this.thuTu = 0,
    this.soCauHoi = 0,
  });

  factory ChapterModel.fromJson(Map<String, dynamic> json) => ChapterModel(
    id:       json['id'] as int,
    monHocId: json['mon_hoc_id'] as int,
    tieuDe:   json['tieu_de'] as String,
    moTa:     json['mo_ta'] as String?,
    thuTu:    json['thu_tu'] as int? ?? 0,
    soCauHoi: json['so_cau_hoi'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    if (id > 0) 'id': id,
    'mon_hoc_id': monHocId,
    'tieu_de': tieuDe,
    'mo_ta': moTa,
    'thu_tu': thuTu,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChapterModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
