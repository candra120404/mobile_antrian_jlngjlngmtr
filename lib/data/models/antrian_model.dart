import 'layanan_model.dart';

class AntrianModel {
  final int id;
  final int userId;
  final int jenisLayananId;
  final String nomorAntrian;
  final String namaPelanggan;
  final String noPlat;
  final String jenisKendaraan;
  final String status;
  final int posisiAntrian;
  final DateTime? selesaiAt;
  final DateTime createdAt;
  final LayananModel? jenisLayanan;

  AntrianModel({
    required this.id,
    required this.userId,
    required this.jenisLayananId,
    required this.nomorAntrian,
    required this.namaPelanggan,
    required this.noPlat,
    required this.jenisKendaraan,
    required this.status,
    required this.posisiAntrian,
    this.selesaiAt,
    required this.createdAt,
    this.jenisLayanan,
  });

  factory AntrianModel.fromJson(Map<String, dynamic> json) {
    return AntrianModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      jenisLayananId: json['jenis_layanan_id'] ?? 0,
      nomorAntrian: json['nomor_antrian'] ?? '',
      namaPelanggan: json['nama_pelanggan'] ?? '',
      noPlat: json['no_plat'] ?? '',
      jenisKendaraan: json['jenis_kendaraan'] ?? '',
      status: json['status'] ?? 'menunggu',
      posisiAntrian: json['posisi_antrian'] ?? 0,
      selesaiAt: json['selesai_at'] != null ? DateTime.parse(json['selesai_at']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      jenisLayanan: json['jenis_layanan'] != null
          ? LayananModel.fromJson(json['jenis_layanan'])
          : null,
    );
  }
}
