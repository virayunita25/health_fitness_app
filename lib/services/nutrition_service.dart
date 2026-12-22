
import '../helpers/api_helper.dart';
import '../models/nutrition_model.dart';

class NutritionService {
  static const String endpoint = 'nutrition';

  // Mengambil semua data nutrition
  static Future<List<NutritionModel>> getAll() async {
    final data = await ApiHelper.get(endpoint);

    return data
        .map((item) => NutritionModel.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  // Mengambil data berdasarkan ID
  static Future<NutritionModel> getById(String id) async {
    final data = await ApiHelper.getById(endpoint, id);

    return NutritionModel.fromJson(data);
  }

  // Menambahkan data nutrition
  static Future<NutritionModel> create(
    NutritionModel nutrition,
  ) async {
    final data = await ApiHelper.post(
      endpoint,
      nutrition.toJson(),
    );

    return NutritionModel.fromJson(data);
  }

  // Mengubah data nutrition
  static Future<NutritionModel> update(
    String id,
    NutritionModel nutrition,
  ) async {
    final data = await ApiHelper.put(
      endpoint,
      id,
      nutrition.toJson(),
    );

    return NutritionModel.fromJson(data);
  }

  // Menghapus data nutrition
  static Future<bool> delete(String id) async {
    return await ApiHelper.delete(endpoint, id);
  }
}
