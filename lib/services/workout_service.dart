
import '../helpers/api_helper.dart';
import '../models/workout_model.dart';

class WorkoutService {
  static const String endpoint = 'workout';

  // Mengambil semua data workout
  static Future<List<WorkoutModel>> getAll() async {
    final data = await ApiHelper.get(endpoint);

    return data
        .map((item) => WorkoutModel.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  // Mengambil data berdasarkan ID
  static Future<WorkoutModel> getById(String id) async {
    final data = await ApiHelper.getById(endpoint, id);

    return WorkoutModel.fromJson(data);
  }

  // Menambahkan data workout
  static Future<WorkoutModel> create(
    WorkoutModel workout,
  ) async {
    final data = await ApiHelper.post(
      endpoint,
      workout.toJson(),
    );

    return WorkoutModel.fromJson(data);
  }

  // Mengubah data workout
  static Future<WorkoutModel> update(
    String id,
    WorkoutModel workout,
  ) async {
    final data = await ApiHelper.put(
      endpoint,
      id,
      workout.toJson(),
    );

    return WorkoutModel.fromJson(data);
  }

  // Menghapus data workout
  static Future<bool> delete(String id) async {
    return await ApiHelper.delete(endpoint, id);
  }
}
