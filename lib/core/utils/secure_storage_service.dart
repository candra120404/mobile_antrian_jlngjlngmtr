import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

class SecureStorageService {
  static final SecureStorageService _instance = SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  final _storage = const FlutterSecureStorage();
  
  // Memori cache untuk web / fallback development
  final Map<String, String> _memoryCache = {};

  Future<void> writeToken(String value) async {
    try {
      _memoryCache['auth_token'] = value;
      await _storage.write(key: 'auth_token', value: value);
    } catch (e) {
      debugPrint('SecureStorage write error (menggunakan memory fallback): $e');
      _memoryCache['auth_token'] = value;
    }
  }

  Future<String?> readToken() async {
    try {
      if (_memoryCache.containsKey('auth_token')) {
        return _memoryCache['auth_token'];
      }
      final token = await _storage.read(key: 'auth_token');
      if (token != null) {
        _memoryCache['auth_token'] = token;
      }
      return token;
    } catch (e) {
      debugPrint('SecureStorage read error (menggunakan memory fallback): $e');
      return _memoryCache['auth_token'];
    }
  }

  Future<void> deleteToken() async {
    try {
      _memoryCache.remove('auth_token');
      await _storage.delete(key: 'auth_token');
    } catch (e) {
      debugPrint('SecureStorage delete error: $e');
    }
  }
}
