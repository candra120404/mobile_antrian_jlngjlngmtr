import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/secure_storage_service.dart';
import '../models/user_model.dart';
import '../../core/constants/api_endpoints.dart';

class AuthRepository {
  final _dioClient = DioClient();
  final _storageService = SecureStorageService();

  // Login
  Future<UserModel> login(String login, String password) async {
    try {
      final response = await _dioClient.dio.post(ApiEndpoints.login, data: {
        'login': login,
        'password': password,
      });

      if (response.statusCode == 200 && response.data['status'] == true) {
        final token = response.data['data']['token'];
        await _storageService.writeToken(token);

        return UserModel.fromJson(response.data['data']['user']);
      } else {
        throw Exception(response.data['message'] ?? 'Gagal login.');
      }
    } on DioException catch (e) {
      final errorMsg = e.response?.data['message'] ?? 'Terjadi kesalahan jaringan.';
      throw Exception(errorMsg);
    }
  }

  // Register
  Future<UserModel> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _dioClient.dio.post(ApiEndpoints.register, data: {
        'name': name,
        'username': username,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      if (response.statusCode == 201 && response.data['status'] == true) {
        final token = response.data['data']['token'];
        await _storageService.writeToken(token);

        return UserModel.fromJson(response.data['data']['user']);
      } else {
        throw Exception(response.data['message'] ?? 'Gagal registrasi.');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final Map<String, dynamic> errors = e.response?.data['errors'] ?? {};
        if (errors.isNotEmpty) {
          final firstError = errors.values.first[0];
          throw Exception(firstError);
        }
      }
      throw Exception(e.response?.data['message'] ?? 'Registrasi gagal. Coba lagi.');
    }
  }

  // Ambil data user saat ini
  Future<UserModel> getProfile() async {
    try {
      final response = await _dioClient.dio.get(ApiEndpoints.profile);
      if (response.statusCode == 200 && response.data['status'] == true) {
        return UserModel.fromJson(response.data['data']);
      } else {
        throw Exception('Gagal memuat profil.');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Koneksi gagal.');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _dioClient.dio.post(ApiEndpoints.logout);
    } finally {
      // Selalu bersihkan token lokal walaupun koneksi ke server gagal
      await _storageService.deleteToken();
    }
  }
}
