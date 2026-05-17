import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../data/models/antrian_model.dart';
import '../../../providers/antrian_provider.dart';

class DetailAntrianScreen extends StatefulWidget {
  final AntrianModel antrian;

  const DetailAntrianScreen({super.key, required this.antrian});

  @override
  State<DetailAntrianScreen> createState() => _DetailAntrianScreenState();
}

class _DetailAntrianScreenState extends State<DetailAntrianScreen> {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    // Memulai tracking posisi & status antrian secara real-time via polling provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AntrianProvider>(context, listen: false)
          .startTrackingPosisi(widget.antrian.id);
    });
  }

  @override
  void dispose() {
    // Menghentikan polling agar tidak terjadi kebocoran memori saat layar ditutup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AntrianProvider>(context, listen: false).stopTrackingPosisi();
    });
    super.dispose();
  }

  void _handleCancelQueue(int id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Batalkan Antrian?",
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          content: Text(
            "Apakah Anda yakin ingin membatalkan tiket antrian ini? Tindakan ini tidak dapat dibatalkan.",
            style: GoogleFonts.outfit(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Tidak",
                style: GoogleFonts.outfit(color: Colors.blueGrey),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context); // Tutup dialog
                final antrianProvider = Provider.of<AntrianProvider>(context, listen: false);
                final success = await antrianProvider.batalkanAntrian(id);
                
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.blueGrey,
                      content: Text(
                        "Antrian Anda berhasil dibatalkan.",
                        style: GoogleFonts.outfit(),
                      ),
                    ),
                  );
                  Navigator.pop(this.context); // Kembali ke dashboard
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text("Ya, Batalkan"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final antrianProvider = Provider.of<AntrianProvider>(context);
    
    // Cari data antrian yang diperbarui dari list provider
    final updatedAntrian = antrianProvider.antrianSaya.firstWhere(
      (e) => e.id == widget.antrian.id,
      orElse: () => widget.antrian,
    );
    
    final livePosisi = antrianProvider.livePosisi;
    final status = updatedAntrian.status.toLowerCase();
    
    final bool isBatal = status == 'batal';
    final bool isSelesai = status == 'selesai';
    final bool isDiproses = status == 'diproses';
    final bool isMenunggu = status == 'menunggu';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9FC),
      appBar: AppBar(
        title: Text(
          "Pelacakan Antrian",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bagian A: Visual Timeline Stepper
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: isBatal
                    ? const CancelStatusTile()
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStep(
                            icon: Icons.hourglass_empty,
                            label: "Menunggu",
                            isActive: isMenunggu || isDiproses || isSelesai,
                            isCurrent: isMenunggu,
                          ),
                          _buildLine(isActive: isDiproses || isSelesai),
                          _buildStep(
                            icon: Icons.local_car_wash,
                            label: "Diproses",
                            isActive: isDiproses || isSelesai,
                            isCurrent: isDiproses,
                          ),
                          _buildLine(isActive: isSelesai),
                          _buildStep(
                            icon: Icons.check_circle_outline,
                            label: "Selesai",
                            isActive: isSelesai,
                            isCurrent: isSelesai,
                          ),
                        ],
                      ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Bagian B: Live Wait Rank Box
            if (isMenunggu || isDiproses)
              Card(
                elevation: 3,
                color: isDiproses ? const Color(0xFF26A69A) : const Color(0xFF0288D1),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.speed,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isDiproses ? "KENDARAAN SEDANG DICUCI" : "SISA ANTRIAN DI DEPAN ANDA",
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white70,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isDiproses
                                  ? "Proses Pembersihan"
                                  : livePosisi != null
                                      ? "${livePosisi.posisi} Kendaraan Lagi"
                                      : "Menghitung...",
                              style: GoogleFonts.outfit(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isDiproses
                                  ? "Estimasi selesai ± 15 menit"
                                  : livePosisi != null
                                      ? "Perkiraan waktu tunggu: ± ${livePosisi.estimasiMenit} Menit"
                                      : "Memuat estimasi...",
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
            const SizedBox(height: 20),
            
            // Bagian C: Struk Tiket Digital Modern (Retro Dashed Card)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                children: [
                  // Sisi Atas Tiket
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "TIKET ANTRIAN ONLINE",
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0288D1),
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              DateFormat('dd MMM yyyy, HH:mm').format(updatedAntrian.createdAt),
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: Column(
                            children: [
                              Text(
                                "NOMOR ANTRIAN",
                                style: GoogleFonts.outfit(
                                  fontSize: 10,
                                  color: Colors.grey.shade400,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              Text(
                                updatedAntrian.nomorAntrian,
                                style: GoogleFonts.outfit(
                                  fontSize: 60,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF1E293B),
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Dashed Line (Garis robek struk menggunakan custom painter atau simple design)
                  Row(
                    children: List.generate(
                      30,
                      (index) => Expanded(
                        child: Container(
                          color: index % 2 == 0 ? Colors.transparent : Colors.grey.shade300,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  
                  // Sisi Bawah Tiket
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildReceiptRow("Nama Pelanggan", updatedAntrian.namaPelanggan),
                        const SizedBox(height: 12),
                        _buildReceiptRow("Plat Nomor", updatedAntrian.noPlat),
                        const SizedBox(height: 12),
                        _buildReceiptRow("Kategori Kendaraan", updatedAntrian.jenisKendaraan.toUpperCase()),
                        const SizedBox(height: 12),
                        _buildReceiptRow(
                          "Layanan Cuci",
                          updatedAntrian.jenisLayanan?.namaLayanan ?? "Cuci Kendaraan",
                        ),
                        const SizedBox(height: 12),
                        _buildReceiptRow(
                          "Biaya Jasa",
                          _currencyFormat.format(updatedAntrian.jenisLayanan?.harga ?? 0),
                          isPrice: true,
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Custom Barcode Simulator untuk detail struk
                        const Center(child: BarcodeMockup()),
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            "TKT-${updatedAntrian.id}-${updatedAntrian.nomorAntrian}",
                            style: GoogleFonts.sourceCodePro(
                              fontSize: 10,
                              color: Colors.blueGrey,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Bagian D: Tombol Batal (Hanya aktif jika antrian berstatus 'menunggu')
            if (isMenunggu)
              OutlinedButton.icon(
                onPressed: antrianProvider.isLoadingAntrian
                    ? null
                    : () => _handleCancelQueue(updatedAntrian.id),
                icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
                label: const Text("Batalkan Antrian Saya"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.redAccent, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Helper Row struk
  Widget _buildReceiptRow(String title, String val, {bool isPrice = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(color: Colors.blueGrey, fontSize: 13),
        ),
        Text(
          val,
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: isPrice ? const Color(0xFF0288D1) : const Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  // Helper pembentuk lingkaran dan teks Stepper
  Widget _buildStep({
    required IconData icon,
    required String label,
    required bool isActive,
    required bool isCurrent,
  }) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isCurrent
                ? const Color(0xFF0288D1)
                : isActive
                    ? const Color(0xFF26A69A)
                    : Colors.grey.shade200,
            shape: BoxShape.circle,
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: const Color(0xFF0288D1).withOpacity(0.4),
                      blurRadius: 8,
                      spreadRadius: 2,
                    )
                  ]
                : null,
          ),
          child: Icon(
            icon,
            color: isActive || isCurrent ? Colors.white : Colors.grey.shade400,
            size: 20,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 11,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            color: isCurrent
                ? const Color(0xFF0288D1)
                : isActive
                    ? const Color(0xFF26A69A)
                    : Colors.blueGrey.shade300,
          ),
        ),
      ],
    );
  }

  // Garis penghubung Stepper
  Widget _buildLine({required bool isActive}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 3,
          color: isActive ? const Color(0xFF26A69A) : Colors.grey.shade200,
        ),
      ),
    );
  }
}

// Widget Status Batal
class CancelStatusTile extends StatelessWidget {
  const CancelStatusTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.redAccent.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.cancel, color: Colors.redAccent, size: 28),
        ),
        const SizedBox(width: 12),
        Text(
          "ANTRIAN TELAH DIBATALKAN",
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.redAccent,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// Mockup Barcode murni visual menggunakan kolom berukuran bervariasi
class BarcodeMockup extends StatelessWidget {
  const BarcodeMockup({super.key});

  @override
  Widget build(BuildContext context) {
    final List<double> widths = [
      3, 1, 4, 2, 1, 5, 2, 1, 3, 1, 4, 2, 1, 3, 2, 4, 1, 5, 1, 2, 3, 1, 4, 2, 1, 3
    ];
    
    return SizedBox(
      height: 35,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: widths
            .map(
              (w) => Container(
                width: w,
                color: Colors.black.withOpacity(0.85),
                margin: const EdgeInsets.symmetric(horizontal: 0.7),
              ),
            )
            .toList(),
      ),
    );
  }
}
