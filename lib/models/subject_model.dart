// Model cho Mon Hoc

class SubjectModel {
  final int id;
  final String ten;
  final String? moTa;
  final String? hinhAnh;
  final int hoatDong;
  final int soChuong; // Aggregated
  final int soCauHoi; // Aggregated

  const SubjectModel({
    required this.id,
    required this.ten,
    this.moTa,
    this.hinhAnh,
    this.hoatDong = 1,
    this.soChuong = 0,
    this.soCauHoi = 0,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) => SubjectModel(
    id:       json['id'] as int,
    ten:      json['ten'] as String,
    moTa:     json['mo_ta'] as String?,
    hinhAnh:  json['hinh_anh'] as String?,
    hoatDong: json['hoat_dong'] as int? ?? 1,
    soChuong: json['so_chuong'] as int? ?? 0,
    soCauHoi: json['so_cau_hoi'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    if (id > 0) 'id': id,
    'ten': ten,
    'mo_ta': moTa,
    'hinh_anh': hinhAnh,
    'hoat_dong': hoatDong,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubjectModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
