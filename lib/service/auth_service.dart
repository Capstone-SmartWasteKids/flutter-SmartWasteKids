// lib/service/auth_service.dart

import 'package:smartwaste/core/network/api_service.dart';

/// Service untuk menangani semua operasi autentikasi.
class AuthService {
  final ApiService _apiService;

  AuthService(this._apiService);

  /// Melakukan login pengguna dengan username dan password.
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    return _apiService.loginUser(username: username, password: password);
  }

  /// Mendaftarkan pengguna baru.
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String namaLengkap,
  }) async {
    return _apiService.registerUser(
      username: username,
      email: email,
      password: password,
      namaLengkap: namaLengkap,
    );
  }

  /// Melakukan login menggunakan akun Google.
  Future<Map<String, dynamic>> loginWithGoogle({
    required String email,
    required String googleId,
    required String namaLengkap,
  }) async {
    return _apiService.loginWithGoogle(
      email: email,
      googleId: googleId,
      namaLengkap: namaLengkap,
    );
  }

  /// Mengirim permintaan reset password ke email pengguna.
  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    return _apiService.forgotPassword(email: email);
  }

  /// Mereset password dengan OTP yang diterima.
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    return _apiService.resetPassword(
      email: email,
      otpCode: otpCode,
      newPassword: newPassword,
    );
  }
}