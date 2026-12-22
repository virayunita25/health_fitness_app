
class NutritionModel {
  final String? id;
  final String jenis;
  final String nama;
  final num kalori;
  final num air;
  final String tanggal;

  NutritionModel({
    this.id,
    required this.jenis,
    required this.nama,
    required this.kalori,
    required this.air,
    required this.tanggal,
  });

  factory NutritionModel.fromJson(Map<String, dynamic> json) {
    return NutritionModel(
      id: json['id']?.toString(),
      jenis: json['jenis']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      kalori: json['kalori'] as num? ?? 0,
      air: json['air'] as num? ?? 0,
      tanggal: json['tanggal']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jenis': jenis,
      'nama': nama,
      'kalori': kalori,
      'air': air,
      'tanggal': tanggal,
    };
  }
}
