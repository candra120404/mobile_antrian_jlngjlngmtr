import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/api_endpoints.dart';
import '../models/layanan_model.dart';
import '../models/antrian_model.dart';
import '../models/posisi_antrian_model.dart';

class AntrianRepository {
  final _dioClient = DioClient();

  // Dapatkan daftar harga layanan yang aktif
  Future<List<LayananModel>> fetchHargaLayanan() async {
    try {
      final response = await _dioClient.dio.get(ApiEndpoints.hargaLayanan);
      if (response.statusCode == 200 && response.data['status'] == true) {
        final List listData = response.data['data'] ?? [];
        return listData.map((e) => LayananModel.fromJson(e)).toList();
      }
      throw Exception('Gagal memuat daftar harga.');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Masalah koneksi.');
    }
  }

  // Buat antrian baru
  Future<AntrianModel> buatAntrianBaru(int jenisLayananId, String noPlat) async {
    try {
      final response = await _dioClient.dio.post(ApiEndpoints.antrian, data: {
        'jenis_layanan_id': jenisLayananId,
        'no_plat': noPlat,
      });

      if (response.statusCode == 201 && response.data['status'] == true) {
        return AntrianModel.fromJson(response.data['data']);
      }
      throw Exception(response.data['message'] ?? 'Gagal membuat antrian.');
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final Map<String, dynamic> errors = e.response?.data['errors'] ?? {};
        if (errors.isNotEmpty) {
          final firstError = errors.values.first[0];
          throw Exception(firstError);
        }
      }
      throw Exception(e.response?.data['message'] ?? 'Gagal mendaftar antrian.');
    }
  }

  // Dapatkan antrian milik saya hari ini
  Future<List<AntrianModel>> fetchAntrianSaya() async {
    try {
      final response = await _dioClient.dio.get(ApiEndpoints.antrianSaya);
      if (response.statusCode == 200 && response.data['status'] == true) {
        final List listData = response.data['data'] ?? [];
        return listData.map((e) => AntrianModel.fromJson(e)).toList();
      }
      throw Exception('Gagal memuat antrian Anda.');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal terhubung.');
    }
  }

  // Cek posisi antrian
  Future<PosisiAntrianModel> cekPosisiAntrian(int antrianId) async {
    try {
      final response = await _dioClient.dio.get(ApiEndpoints.posisiAntrian(antrianId));
      if (response.statusCode == 200 && response.data['status'] == true) {
        return PosisiAntrianModel.fromJson(response.data['data']);
      }
      throw Exception('Gagal memuat posisi antrian.');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal melacak posisi.');
    }
  }

  // Batalkan antrian
  Future<void> batalkanAntrian(int antrianId) async {
    try {
      final response = await _dioClient.dio.delete(ApiEndpoints.batalkanAntrian(antrianId));
      if (response.statusCode != 200 || response.data['status'] != true) {
        throw Exception(response.data['message'] ?? 'Gagal membatalkan antrian.');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Kesalahan membatalkan antrian.');
    }
  }
}
