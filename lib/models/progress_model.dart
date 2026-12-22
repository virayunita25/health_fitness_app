
class ProgressModel {
  final String? id;
  final num langkah;
  final num kalori;
  final num durasi;
  final num berat;
  final String tanggal;

  ProgressModel({
    this.id,
    required this.langkah,
    required this.kalori,
    required this.durasi,
    required this.berat,
    required this.tanggal,
  });

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      id: json['id']?.toString(),
      langkah: json['langkah'] as num? ?? 0,
      kalori: json['kalori'] as num? ?? 0,
      durasi: json['durasi'] as num? ?? 0,
      berat: json['berat'] as num? ?? 0,
      tanggal: json['tanggal']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'langkah': langkah,
      'kalori': kalori,
      'durasi': durasi,
      'berat': berat,
      'tanggal': tanggal,
    };
  }
}
