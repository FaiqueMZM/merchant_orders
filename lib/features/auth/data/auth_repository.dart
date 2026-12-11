import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/api_client.dart';
import 'merchant.dart';

/// Thrown with a message that is safe to show to the user.
class AuthException implements Exception {
  AuthException(this.message);
  final String message;
}

/// Talks to the backend and stores the session on the device.
class AuthRepository {
  AuthRepository({required this._dio, FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final Dio _dio;
  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth_token';
  static const _nameKey = 'merchant_name';
  static const _emailKey = 'merchant_email';

  /// Token for the current run of the app (kept even if "Remember me" is off).
  String? token;

  Future<Merchant> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final Map<String, dynamic> data;
      if (ApiConfig.useFakeBackend) {
        data = await _fakeLogin(email, password);
      } else {
        final res = await _dio.post(
          '/auth/login',
          data: {'email': email, 'password': password},
        );
        data = res.data as Map<String, dynamic>;
      }

      final merchant = Merchant.fromJson(
        data['merchant'] as Map<String, dynamic>,
      );
      token = data['token'] as String;

      // Only persist the session if the user asked us to remember them.
      if (rememberMe) {
        await _storage.write(key: _tokenKey, value: token);
        await _storage.write(key: _nameKey, value: merchant.name);
        await _storage.write(key: _emailKey, value: merchant.email);
      }
      return merchant;
    } on DioException catch (e) {
      throw AuthException(_messageFor(e));
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Something went wrong. Please try again.');
    }
  }

  /// Returns the saved merchant, or null if nobody is remembered.
  Future<Merchant?> restoreSession() async {
    try {
      final saved = await _storage.read(key: _tokenKey);
      final name = await _storage.read(key: _nameKey);
      final email = await _storage.read(key: _emailKey);
      if (saved == null || name == null || email == null) return null;
      token = saved;
      return Merchant(name: name, email: email);
    } catch (_) {
      return null; // Corrupt/unreadable storage: just ask for login again.
    }
  }

  Future<void> logout() async {
    token = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _nameKey);
    await _storage.delete(key: _emailKey);
  }

  /// TEMPORARY stand-in for the mock server. Remove with useFakeBackend.
  Future<Map<String, dynamic>> _fakeLogin(String email, String password) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (email == 'demo@merchant.lk' && password == 'password123') {
      return {
        'token': 'fake-token',
        'merchant': {'name': 'Iphone Store', 'email': email},
      };
    }
    throw AuthException('Invalid email or password.');
  }

  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The request timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 401 || code == 403) return 'Invalid email or password.';
        return 'Server error ($code). Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
