import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/network_error.dart';
import 'merchant.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
}

class AuthRepository {
  AuthRepository({required this._dio, FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final Dio _dio;
  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth_token';
  static const _nameKey = 'merchant_name';
  static const _emailKey = 'merchant_email';

  // Kept in memory for API calls; saved to storage only with "Remember me".
  String? token;

  Future<Merchant> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final Merchant merchant;
    final String newToken;
    try {
      final res = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      final data = res.data as Map<String, dynamic>;
      merchant = Merchant.fromJson(data['merchant'] as Map<String, dynamic>);
      newToken = data['token'] as String;
    } on DioException catch (e) {
      throw AuthException(_loginMessage(e));
    } catch (_) {
      throw AuthException('Unexpected response from the server.');
    }

    token = newToken;
    if (rememberMe) await _saveSession(newToken, merchant);
    return merchant;
  }

  Future<Merchant?> restoreSession() async {
    try {
      final saved = await _storage.read(key: _tokenKey);
      final name = await _storage.read(key: _nameKey);
      final email = await _storage.read(key: _emailKey);
      if (saved == null || name == null || email == null) return null;
      token = saved;
      return Merchant(name: name, email: email);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    token = null;
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _nameKey);
      await _storage.delete(key: _emailKey);
    } catch (_) {}
  }

  Future<void> _saveSession(String token, Merchant merchant) async {
    try {
      await _storage.write(key: _tokenKey, value: token);
      await _storage.write(key: _nameKey, value: merchant.name);
      await _storage.write(key: _emailKey, value: merchant.email);
    } catch (_) {}
  }

  String _loginMessage(DioException e) {
    final code = e.response?.statusCode;
    if (e.type == DioExceptionType.badResponse &&
        (code == 400 || code == 401 || code == 403)) {
      return 'Invalid email or password.';
    }
    return messageForDioError(e);
  }
}
