import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl/intl.dart';

import '../../../data/models/layanan_model.dart';
import '../../../providers/antrian_provider.dart';

class BuatAntrianScreen extends StatefulWidget {
  const BuatAntrianScreen({super.key});

  @override
  State<BuatAntrianScreen> createState() => _BuatAntrianScreenState();
}

class _BuatAntrianScreenState extends State<BuatAntrianScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noPlatController = TextEditingController();
  
  LayananModel? _selectedLayanan;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void dispose() {
    _noPlatController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (_selectedLayanan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.amber.shade800,
          behavior: SnackBarBehavior.floating,
          content: Text(
            "Silakan pilih jenis layanan terlebih dahulu.",
            style: GoogleFonts.outfit(),
          ),
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      final antrianProvider = Provider.of<AntrianProvider>(context, listen: false);
      
      // Sanitasi plat nomor: jadikan huruf besar, hapus spasi berlebih
      final platNo = _noPlatController.text.trim().toUpperCase();
      
      final success = await antrianProvider.buatAntrian(
        _selectedLayanan!.id,
        platNo,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF26A69A), // success teal
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Pendaftaran antrian berhasil! Nomor antrian telah dibuat.",
                    style: GoogleFonts.outfit(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
        Navigator.pop(context); // Kembali ke Dashboard, antrianProvider otomatis mendeteksi tiket aktif
      } else if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    antrianProvider.errorMessage ?? "Gagal mengambil antrian. Coba lagi.",
                    style: GoogleFonts.outfit(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final antrianProvider = Provider.of<AntrianProvider>(context);
    final isSubmitting = antrianProvider.isSubmittingQueue;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9FC),
      appBar: AppBar(
        title: Text(
          "Ambil Tiket Antrian",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: isSubmitting ? null : () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Step 1: Pilih Layanan
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0288D1).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.dry_cleaning_outlined, color: Color(0xFF0288D1), size: 18),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "LANGKAH 1: PILIH LAYANAN",
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0288D1),
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  if (antrianProvider.layananList.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            "Memuat daftar harga layanan...",
                            style: GoogleFonts.outfit(color: Colors.blueGrey),
                          ),
                        ),
                      ),
                    )
                  else
                    // Menampilkan list layanan sebagai kartu yang interaktif
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: antrianProvider.layananList.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final layanan = antrianProvider.layananList[index];
                        final isSelected = _selectedLayanan?.id == layanan.id;
                        final isMobil = layanan.jenisKendaraan.toLowerCase() == 'mobil';

                        return GestureDetector(
                          onTap: isSubmitting
                              ? null
                              : () {
                                  setState(() {
                                    _selectedLayanan = layanan;
                                  });
                                },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF0288D1)
                                    : Colors.white,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isSelected
                                      ? const Color(0x150288D1)
                                      : const Color(0x05000000),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isMobil
                                        ? const Color(0xFF0288D1).withOpacity(0.06)
                                        : const Color(0xFF26A69A).withOpacity(0.06),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isMobil ? Icons.directions_car : Icons.motorcycle,
                                    color: isMobil ? const Color(0xFF0288D1) : const Color(0xFF26A69A),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        layanan.namaLayanan,
                                        style: GoogleFonts.outfit(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF1E293B),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "Kategori: ${layanan.jenisKendaraan.toUpperCase()}",
                                        style: GoogleFonts.outfit(
                                          fontSize: 11,
                                          color: Colors.blueGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      _currencyFormat.format(layanan.harga),
                                      style: GoogleFonts.outfit(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF0288D1),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Padding(
                                        padding: EdgeInsets.only(top: 4),
                                        child: Icon(
                                          Icons.check_circle,
                                          color: Color(0xFF0288D1),
                                          size: 18,
                                        ),
                                      )
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    
                  const SizedBox(height: 28),
                  
                  // Step 2: Input Plat Nomor
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0288D1).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.font_download_outlined, color: Color(0xFF0288D1), size: 18),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "LANGKAH 2: INPUT PLAT NOMOR",
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0288D1),
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Input Box Plat Nomor dengan auto-kapitalisasi & validasi regex
                  TextFormField(
                    controller: _noPlatController,
                    textCapitalization: TextCapitalization.characters,
                    enabled: !isSubmitting,
                    decoration: const InputDecoration(
                      labelText: "Nomor Plat Kendaraan",
                      hintText: "Contoh: B 1234 XYZ",
                      prefixIcon: Icon(Icons.crop_portrait, color: Color(0xFF0288D1)),
                      helperText: "Format berupa huruf, angka, dan spasi (maksimal 15 karakter).",
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Plat nomor wajib diisi.";
                      }
                      
                      final cleanPlat = value.trim();
                      if (cleanPlat.length > 15) {
                        return "Maksimal plat nomor adalah 15 karakter.";
                      }
                      
                      // Regex validasi sesuai panduan Laravel: hanya huruf, angka, dan spasi
                      final platRegex = RegExp(r'^[a-zA-Z0-9\s]+$');
                      if (!platRegex.hasMatch(cleanPlat)) {
                        return "Plat nomor hanya boleh berisi huruf, angka, dan spasi.";
                      }
                      
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 36),
                  
                  // Tombol pendaftaran dengan pencegahan double submit
                  isSubmitting
                      ? const Center(
                          child: SpinKitWave(
                            color: Color(0xFF0288D1),
                            size: 40.0,
                          ),
                        )
                      : ElevatedButton(
                          onPressed: _handleSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0288D1),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shadowColor: Colors.blue.shade100,
                            elevation: 4,
                          ),
                          child: const Text("Ambil Tiket Sekarang"),
                        ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          
          // Spinner overlay transparan jika sedang loading di background
          if (isSubmitting)
            Container(
              color: Colors.black12,
              child: const Center(
                child: SpinKitDoubleBounce(
                  color: Color(0xFF0288D1),
                  size: 80.0,
                ),
              ),
            )
        ],
      ),
    );
  }
}
