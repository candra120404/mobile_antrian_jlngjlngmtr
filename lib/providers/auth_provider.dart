import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../core/utils/secure_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final SecureStorageService _storageService = SecureStorageService();

  UserModel? _user;
  bool _isLoading = false;
  bool _isAutoLoading = true;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAutoLoading => _isAutoLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    autoLogin();
  }

  // Auto Login ketika aplikasi pertama kali dibuka
  Future<void> autoLogin() async {
    _isAutoLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _storageService.readToken();
      if (token != null) {
        _user = await _authRepository.getProfile();
      }
    } catch (e) {
      debugPrint('Auto-login gagal (token kadaluarsa / server offline): $e');
      await _storageService.deleteToken();
      _user = null;
    } finally {
      _isAutoLoading = false;
      notifyListeners();
    }
  }

  // Bersihkan pesan error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Login
  Future<bool> login(String loginIdentifier, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authRepository.login(loginIdentifier, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Register Pelanggan
  Future<bool> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authRepository.register(
        name: name,
        username: username,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authRepository.logout();
    } catch (e) {
      debugPrint('Logout error pada server: $e');
    } finally {
      _user = null;
      _isLoading = false;
      notifyListeners();
    }
  }
}
