import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl/intl.dart';

import '../../../data/models/layanan_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/antrian_provider.dart';
import '../antrian/buat_antrian_screen.dart';
import '../antrian/detail_antrian_screen.dart';
import '../profile/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    // Memuat data harga & antrian secara asinkron saat dashboard dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AntrianProvider>(context, listen: false).fetchLayanan();
      Provider.of<AntrianProvider>(context, listen: false).fetchAntrianSaya();
    });
  }

  Future<void> _handleRefresh() async {
    await Provider.of<AntrianProvider>(context, listen: false).fetchLayanan();
    await Provider.of<AntrianProvider>(context, listen: false).fetchAntrianSaya();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final antrianProvider = Provider.of<AntrianProvider>(context);
    final activeTicket = antrianProvider.activeAntrian;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          },
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF0288D1).withValues(alpha: 0.1),
                child: const Icon(Icons.person, color: Color(0xFF0288D1)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Halo,",
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: Colors.blueGrey,
                      ),
                    ),
                    Text(
                      authProvider.user?.name ?? "Pelanggan",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: const Color(0xFF0288D1),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              
              // Bagian 1: Karcis/Antrian Aktif Pelanggan
              Text(
                "Tiket Antrian Aktif",
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 10),
              
              if (antrianProvider.isLoadingAntrian)
                const CardLoadingPlaceholder()
              else if (activeTicket != null)
                ActiveQueueCard(
                  ticket: activeTicket,
                  livePosisi: antrianProvider.livePosisi,
                  currencyFormat: _currencyFormat,
                  onLacak: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailAntrianScreen(antrian: activeTicket),
                      ),
                    );
                  },
                )
              else
                const EmptyQueueCard(),
                
              const SizedBox(height: 24),
              
              // Bagian 2: Katalog Layanan & Daftar Harga
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Layanan & Daftar Harga",
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  if (antrianProvider.isLoadingLayanan)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0288D1)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              
              if (antrianProvider.layananList.isEmpty && !antrianProvider.isLoadingLayanan)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        "Daftar harga tidak tersedia.",
                        style: GoogleFonts.outfit(color: Colors.blueGrey),
                      ),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: antrianProvider.layananList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final layanan = antrianProvider.layananList[index];
                    return LayananListItem(
                      layanan: layanan,
                      currencyFormat: _currencyFormat,
                    );
                  },
                ),
                
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget Loading Placeholder
class CardLoadingPlaceholder extends StatelessWidget {
  const CardLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Center(
        child: SpinKitFadingCircle(
          color: Color(0xFF0288D1),
          size: 50.0,
        ),
      ),
    );
  }
}

// Widget Tampilan Tiket Aktif (Premium Water Theme Card)
class ActiveQueueCard extends StatelessWidget {
  final dynamic ticket;
  final dynamic livePosisi;
  final NumberFormat currencyFormat;
  final VoidCallback onLacak;

  const ActiveQueueCard({
    super.key,
    required this.ticket,
    required this.livePosisi,
    required this.currencyFormat,
    required this.onLacak,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDiproses = ticket.status == 'diproses';
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDiproses
              ? [const Color(0xFF00796B), const Color(0xFF26A69A)] // Teal jika sedang diproses
              : [const Color(0xFF01579B), const Color(0xFF0288D1)], // Blue jika menunggu
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDiproses
                ? const Color(0x3026A69A)
                : const Color(0x300288D1),
            blurRadius: 16,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Stack(
        children: [
          // Background Design Water Wave
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.water_drop,
              size: 150,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.jenisLayanan?.namaLayanan ?? "Cuci Kendaraan",
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Nomor Plat: ${ticket.noPlat}",
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ),
                    
                    // Status Badge Menyala
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDiproses
                            ? Colors.green.withOpacity(0.25)
                            : Colors.amber.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDiproses ? Colors.greenAccent : Colors.amberAccent,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        ticket.status.toUpperCase(),
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDiproses ? Colors.greenAccent : Colors.amberAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(color: Colors.white24, height: 1),
                ),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "NOMOR ANTRIAN",
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            color: Colors.white60,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ticket.nomorAntrian,
                          style: GoogleFonts.outfit(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                    
                    // Live tracking preview
                    if (livePosisi != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            livePosisi.posisi == 0
                                ? "KENDARAAN ANDA"
                                : "SISA ANTRIAN DI DEPAN",
                            style: GoogleFonts.outfit(
                              fontSize: 9,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            livePosisi.posisi == 0
                                ? "SEDANG DICUCI"
                                : "${livePosisi.posisi} Kendaraan",
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            "Estimasi: ± ${livePosisi.estimasiMenit} Menit",
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: Colors.white70,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ],
                      )
                    else
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          ),
                        ],
                      ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                ElevatedButton(
                  onPressed: onLacak,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: ticket.status == 'diproses'
                        ? const Color(0xFF00796B)
                        : const Color(0xFF01579B),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.track_changes, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        "Lacak Posisi Real-time",
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Widget Empty State Card
class EmptyQueueCard extends StatelessWidget {
  const EmptyQueueCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: Column(
          children: [
            Icon(
              Icons.local_play_outlined,
              size: 60,
              color: Colors.blueGrey.shade200,
            ),
            const SizedBox(height: 12),
            Text(
              "Belum Ada Antrian Aktif",
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Anda belum memiliki tiket antrian aktif hari ini.",
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BuatAntrianScreen()),
                );
              },
              icon: const Icon(Icons.add, size: 20),
              label: const Text("Ambil Antrian Baru"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0288D1),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget Item Layanan Cuci & Harga
class LayananListItem extends StatelessWidget {
  final LayananModel layanan;
  final NumberFormat currencyFormat;

  const LayananListItem({
    super.key,
    required this.layanan,
    required this.currencyFormat,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobil = layanan.jenisKendaraan.toLowerCase() == 'mobil';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          // Icon visual jenis kendaraan
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isMobil
                  ? const Color(0xFF0288D1).withOpacity(0.08)
                  : const Color(0xFF26A69A).withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isMobil ? Icons.directions_car : Icons.motorcycle,
              color: isMobil ? const Color(0xFF0288D1) : const Color(0xFF26A69A),
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          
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
                  isMobil ? "Kategori: Mobil" : "Kategori: Sepeda Motor",
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
          ),
          
          // Harga
          Text(
            currencyFormat.format(layanan.harga),
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0288D1),
            ),
          ),
        ],
      ),
    );
  }
}
