// lib/service/user_service.dart

import 'dart:io';
import 'package:smartwaste/core/network/api_service.dart';

/// Service untuk menangani operasi terkait data pengguna.
class UserService {
  final ApiService _apiService;

  UserService(this._apiService);

  /// Mengambil data profil pengguna yang sedang login.
  Future<Map<String, dynamic>> getProfile({required String token}) async {
    return _apiService.getUserProfile(token: token);
  }

  /// Memperbarui data profil pengguna.
  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required Map<String, dynamic> userData,
  }) async {
    return _apiService.updateUserProfile(token: token, userData: userData);
  }

  /// Mengambil riwayat aktivitas pengguna.
  Future<Map<String, dynamic>> getActivities({required String token}) async {
    return _apiService.getUserActivities(token: token);
  }

  /// Mengubah password pengguna.
  Future<Map<String, dynamic>> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    return _apiService.changePassword(
      token: token,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  /// Mengunggah foto profil pengguna.
  Future<Map<String, dynamic>> uploadProfilePhoto({
    required String token,
    required File imageFile,
  }) async {
    return _apiService.uploadProfilePhoto(token: token, imageFile: imageFile);
  }
}