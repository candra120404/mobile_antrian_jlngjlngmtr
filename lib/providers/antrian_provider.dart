import 'dart:async';
import 'package:flutter/material.dart';
import '../data/models/layanan_model.dart';
import '../data/models/antrian_model.dart';
import '../data/models/posisi_antrian_model.dart';
import '../data/repositories/antrian_repository.dart';

class AntrianProvider extends ChangeNotifier {
  final AntrianRepository _antrianRepository = AntrianRepository();

  List<LayananModel> _layananList = [];
  List<AntrianModel> _antrianSaya = [];
  PosisiAntrianModel? _livePosisi;
  
  bool _isLoadingLayanan = false;
  bool _isLoadingAntrian = false;
  bool _isSubmittingQueue = false;
  String? _errorMessage;
  Timer? _timer;

  // Getters
  List<LayananModel> get layananList => _layananList;
  List<AntrianModel> get antrianSaya => _antrianSaya;
  PosisiAntrianModel? get livePosisi => _livePosisi;
  
  bool get isLoadingLayanan => _isLoadingLayanan;
  bool get isLoadingAntrian => _isLoadingAntrian;
  bool get isSubmittingQueue => _isSubmittingQueue;
  String? get errorMessage => _errorMessage;

  // Mencari antrian aktif milik user hari ini (yang berstatus 'menunggu' atau 'diproses')
  AntrianModel? get activeAntrian {
    for (var antrian in _antrianSaya) {
      if (antrian.status == 'menunggu' || antrian.status == 'diproses') {
        return antrian;
      }
    }
    return null;
  }

  // Membersihkan pesan error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Mengambil daftar Layanan & Harga
  Future<void> fetchLayanan() async {
    _isLoadingLayanan = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _layananList = await _antrianRepository.fetchHargaLayanan();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingLayanan = false;
      notifyListeners();
    }
  }

  // Mengambil daftar Antrian Saya Hari Ini
  Future<void> fetchAntrianSaya() async {
    _isLoadingAntrian = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _antrianSaya = await _antrianRepository.fetchAntrianSaya();
      
      // Jika ada antrian aktif, perbarui pelacakan posisinya secara instan
      final active = activeAntrian;
      if (active != null) {
        fetchPosisi(active.id);
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingAntrian = false;
      notifyListeners();
    }
  }

  // Mengambil posisi antrian aktif dari server secara langsung
  Future<void> fetchPosisi(int antrianId) async {
    try {
      _livePosisi = await _antrianRepository.cekPosisiAntrian(antrianId);
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal memuat posisi antrian secara live: $e');
    }
  }

  // Simulasi pembaruan real-time menggunakan Timer Polling (setiap 20 detik)
  void startTrackingPosisi(int antrianId) {
    _timer?.cancel();
    fetchPosisi(antrianId); // Fetch langsung untuk pertama kali

    _timer = Timer.periodic(const Duration(seconds: 20), (timer) async {
      // Panggil server untuk update posisi
      await fetchPosisi(antrianId);
      
      // Sinkronkan juga daftar antrian utama agar status sinkron
      try {
        final freshList = await _antrianRepository.fetchAntrianSaya();
        _antrianSaya = freshList;
        notifyListeners();
      } catch (e) {
        debugPrint('Timer sync error: $e');
      }
    });
  }

  // Mematikan timer pelacakan
  void stopTrackingPosisi() {
    _timer?.cancel();
    _timer = null;
    _livePosisi = null;
    notifyListeners();
  }

  // Membuat Tiket Antrian Baru
  Future<bool> buatAntrian(int layananId, String noPlat) async {
    _isSubmittingQueue = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ticket = await _antrianRepository.buatAntrianBaru(layananId, noPlat);
      
      // Tambahkan ke daftar antrian lokal di bagian atas
      _antrianSaya.insert(0, ticket);
      
      // Mulai melacak antrian yang baru dibuat ini
      startTrackingPosisi(ticket.id);
      
      _isSubmittingQueue = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSubmittingQueue = false;
      notifyListeners();
      return false;
    }
  }

  // Membatalkan antrian
  Future<bool> batalkanAntrian(int antrianId) async {
    _isLoadingAntrian = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _antrianRepository.batalkanAntrian(antrianId);
      
      // Hentikan live polling tracker
      stopTrackingPosisi();
      
      // Perbarui antrian lokal
      await fetchAntrianSaya();
      
      _isLoadingAntrian = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoadingAntrian = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
