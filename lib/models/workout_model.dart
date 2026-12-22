
class WorkoutModel {
  final String? id;
  final String nama;
  final String kategori;
  final num durasi;
  final num kalori;
  final String tanggal;

  WorkoutModel({
    this.id,
    required this.nama,
    required this.kategori,
    required this.durasi,
    required this.kalori,
    required this.tanggal,
  });

  factory WorkoutModel.fromJson(Map<String, dynamic> json) {
    return WorkoutModel(
      id: json['id']?.toString(),
      nama: json['nama']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      durasi: json['durasi'] as num? ?? 0,
      kalori: json['kalori'] as num? ?? 0,
      tanggal: json['tanggal']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'kategori': kategori,
      'durasi': durasi,
      'kalori': kalori,
      'tanggal': tanggal,
    };
  }
}
