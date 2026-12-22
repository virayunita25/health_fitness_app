import '../helpers/api_helper.dart';
import '../models/user_model.dart';

class AuthService {
  static const String endpoint = 'users';

  // REGISTER
  static Future<UserModel> register(UserModel user) async {
    final users = await ApiHelper.get(endpoint);

    final emailExists = users.any((item) {
      final data = Map<String, dynamic>.from(item);
      return data['email'].toString().toLowerCase() == user.email.toLowerCase();
    });

    if (emailExists) {
      throw Exception('Email sudah terdaftar');
    }

    final result = await ApiHelper.post(endpoint, user.toJson());

    return UserModel.fromJson(result);
  }

  // LOGIN
  static Future<UserModel> login(String email, String password) async {
    final users = await ApiHelper.get(endpoint);

    for (final item in users) {
      final data = Map<String, dynamic>.from(item);

      final emailApi = data['email']?.toString().trim().toLowerCase() ?? '';

      final passwordApi = data['password']?.toString() ?? '';

      if (emailApi == email.trim().toLowerCase() && passwordApi == password) {
        return UserModel.fromJson(data);
      }
    }

    throw Exception('Email atau password salah');
  }
}
