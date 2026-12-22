import '../helpers/api_helper.dart';
import '../models/health_model.dart';

class HealthService {
  static const String endpoint = 'health';

  // Menampilkan semua data
  static Future<List<HealthModel>> getAll() async {
    final result = await ApiHelper.get(endpoint);

    return result
        .map((item) => HealthModel.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  // Menampilkan data berdasarkan ID
  static Future<HealthModel> getById(String id) async {
    final result = await ApiHelper.getById(endpoint, id);
    return HealthModel.fromJson(result);
  }

  // Menambahkan data
  static Future<HealthModel> create(
    HealthModel health,
  ) async {
    final result = await ApiHelper.post(
      endpoint,
      health.toJson(),
    );

    return HealthModel.fromJson(result);
  }

  // Mengubah data
  static Future<HealthModel> update(
    String id,
    HealthModel health,
  ) async {
    final result = await ApiHelper.put(
      endpoint,
      id,
      health.toJson(),
    );

    return HealthModel.fromJson(result);
  }

  // Menghapus data
  static Future<bool> delete(String id) async {
    return await ApiHelper.delete(endpoint, id);
  }
}