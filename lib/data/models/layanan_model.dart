class LayananModel {
  final int id;
  final String namaLayanan;
  final String jenisKendaraan;
  final double harga;
  final bool isActive;

  LayananModel({
    required this.id,
    required this.namaLayanan,
    required this.jenisKendaraan,
    required this.harga,
    required this.isActive,
  });

  factory LayananModel.fromJson(Map<String, dynamic> json) {
    return LayananModel(
      id: json['id'] ?? 0,
      namaLayanan: json['nama_layanan'] ?? '',
      jenisKendaraan: json['jenis_kendaraan'] ?? '',
      harga: double.tryParse(json['harga'].toString()) ?? 0.0,
      isActive: json['is_active'] == true || json['is_active'] == 1 || json['is_active'] == '1',
    );
  }
}
