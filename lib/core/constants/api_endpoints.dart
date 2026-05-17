import 'package:flutter/foundation.dart';

class ApiEndpoints {
  // Secara cerdas mendeteksi platform:
  // - Web: Menggunakan http://127.0.0.1:8000/api (Localhost)
  // - Android Emulator: Menggunakan http://10.0.2.2:8000/api
  // - iOS/Device Fisik: Silakan ubah ke IP Laptop Anda, contoh: http://192.168.1.10:8000/api
  static const String baseUrl = kIsWeb 
      ? 'http://127.0.0.1:8000/api' 
      : 'http://10.0.2.2:8000/api';

  // Endpoints Autentikasi
  static const String register = '/register';
  static const String login = '/login';
  static const String profile = '/me';
  static const String logout = '/logout';

  // Endpoints Layanan & Antrian
  static const String hargaLayanan = '/harga';
  static const String antrian = '/antrian';
  static const String antrianSaya = '/antrian/saya';

  // Helper untuk endpoints dinamis
  static String posisiAntrian(int id) => '/antrian/$id/posisi';
  static String batalkanAntrian(int id) => '/antrian/$id';
}
