
class HealthModel {
  final String? id;
  final String nama;
  final num berat;
  final num tinggi;
  final num detakjantung;
  final String? tekanandarah;
  final num tidur;
  final num air;
  final String? createdAt;

  HealthModel({
    this.id,
    required this.nama,
    required this.berat,
    required this.tinggi,
    required this.detakjantung,
    this.tekanandarah,
    required this.tidur,
    required this.air,
    this.createdAt,
  });

  factory HealthModel.fromJson(Map<String, dynamic> json) {
    return HealthModel(
      id: json['id']?.toString(),
      nama: json['nama']?.toString() ?? '',
      berat: json['berat'] as num? ?? 0,
      tinggi: json['tinggi'] as num? ?? 0,
      detakjantung: json['detakjantung'] as num? ?? 0,
      tekanandarah: json['tekanandarah']?.toString(),
      tidur: json['tidur'] as num? ?? 0,
      air: json['air'] as num? ?? 0,
      createdAt: json['createdAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'berat': berat,
      'tinggi': tinggi,
      'detakjantung': detakjantung,
      'tekanandarah': tekanandarah,
      'tidur': tidur,
      'air': air,
    };
  }
}
