
import '../helpers/api_helper.dart';
import '../models/progress_model.dart';

class ProgressService {
  static const String endpoint = 'progress';

  // Mengambil semua data progress
  static Future<List<ProgressModel>> getAll() async {
    final data = await ApiHelper.get(endpoint);

    return data
        .map((item) => ProgressModel.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  // Mengambil data berdasarkan ID
  static Future<ProgressModel> getById(String id) async {
    final data = await ApiHelper.getById(endpoint, id);

    return ProgressModel.fromJson(data);
  }

  // Menambahkan data progress
  static Future<ProgressModel> create(
    ProgressModel progress,
  ) async {
    final data = await ApiHelper.post(
      endpoint,
      progress.toJson(),
    );

    return ProgressModel.fromJson(data);
  }

  // Mengubah data progress
  static Future<ProgressModel> update(
    String id,
    ProgressModel progress,
  ) async {
    final data = await ApiHelper.put(
      endpoint,
      id,
      progress.toJson(),
    );

    return ProgressModel.fromJson(data);
  }

  // Menghapus data progress
  static Future<bool> delete(String id) async {
    return await ApiHelper.delete(endpoint, id);
  }
}
