
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiHelper {
  // Database users dan health
  static const String defaultBaseUrl =
      'https://6b28cc214c7d6cb62fd2b177.mockapi.io';

  // Database nutrition dan workout
  static const String nutritionWorkoutBaseUrl =
      'https://6b2a2e749778255df6345c1c.mockapi.io';

  // Database progress
  static const String progressBaseUrl =
      'https://6b2a304d9778255df6345d86.mockapi.io';

  static const Duration timeoutDuration =
      Duration(seconds: 15);

  // Menentukan URL berdasarkan endpoint
  static String getBaseUrl(String endpoint) {
    switch (endpoint.replaceAll('/', '')) {
      case 'nutrition':
      case 'workout':
        return nutritionWorkoutBaseUrl;

      case 'progress':
        return progressBaseUrl;

      case 'users':
      case 'health':
      default:
        return defaultBaseUrl;
    }
  }

  // Membuat URL request
  static Uri _buildUri(String endpoint, [String? id]) {
    final baseUrl = getBaseUrl(endpoint);
    final cleanEndpoint = endpoint.replaceAll('/', '');

    if (id != null) {
      return Uri.parse('$baseUrl/$cleanEndpoint/$id');
    }

    return Uri.parse('$baseUrl/$cleanEndpoint');
  }

  // GET semua data
  static Future<List<dynamic>> get(String endpoint) async {
    final response = await http
        .get(_buildUri(endpoint))
        .timeout(timeoutDuration);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception(
      'Gagal mengambil data: ${response.statusCode} ${response.body}',
    );
  }

  // GET berdasarkan ID
  static Future<Map<String, dynamic>> getById(
    String endpoint,
    String id,
  ) async {
    final response = await http
        .get(_buildUri(endpoint, id))
        .timeout(timeoutDuration);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Data tidak ditemukan: ${response.statusCode}',
    );
  }

  // POST tambah data
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .post(
          _buildUri(endpoint),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data),
        )
        .timeout(timeoutDuration);

    if (response.statusCode == 201 ||
        response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Gagal menambahkan data: ${response.statusCode} ${response.body}',
    );
  }

  // PUT update data
  static Future<Map<String, dynamic>> put(
    String endpoint,
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .put(
          _buildUri(endpoint, id),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data),
        )
        .timeout(timeoutDuration);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Gagal memperbarui data: ${response.statusCode} ${response.body}',
    );
  }

  // DELETE hapus data
  static Future<bool> delete(
    String endpoint,
    String id,
  ) async {
    final response = await http
        .delete(_buildUri(endpoint, id))
        .timeout(timeoutDuration);

    if (response.statusCode == 200 ||
        response.statusCode == 204) {
      return true;
    }

    throw Exception(
      'Gagal menghapus data: ${response.statusCode} ${response.body}',
    );
  }
}
