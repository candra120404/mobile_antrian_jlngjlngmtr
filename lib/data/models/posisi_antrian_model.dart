class PosisiAntrianModel {
  final String nomorAntrian;
  final String status;
  final int posisi;
  final int estimasiMenit;
  final int totalMenunggu;

  PosisiAntrianModel({
    required this.nomorAntrian,
    required this.status,
    required this.posisi,
    required this.estimasiMenit,
    required this.totalMenunggu,
  });

  factory PosisiAntrianModel.fromJson(Map<String, dynamic> json) {
    return PosisiAntrianModel(
      nomorAntrian: json['nomor_antrian'] ?? '',
      status: json['status'] ?? '',
      posisi: json['posisi'] ?? 0,
      estimasiMenit: json['estimasi_menit'] ?? 0,
      totalMenunggu: json['total_menunggu'] ?? 0,
    );
  }
}
