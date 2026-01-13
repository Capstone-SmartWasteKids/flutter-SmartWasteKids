import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/models/user_model.dart';
import 'auth_provider.dart';

class UserProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  String _errorMessage = '';

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  /// Memperbarui profil pengguna (nama, email).
  Future<bool> updateProfile({
    required BuildContext context,
    required String namaLengkap,
    required String email,
  }) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) return false;

    _setLoadingState();
    try {
      final token = await authProvider.getToken();
      if (token == null) {
        _errorMessage = 'Token tidak ditemukan';
        return false;
      }
      final response = await _apiService.updateUserProfile(
        userId: authProvider.user!.idUsers.toString(),
        token: token,
        userData: {'nama_lengkap': namaLengkap, 'email': email},
      );

      if (response['success']) {
        // Perbarui data pengguna di AuthProvider
        final updatedUser = authProvider.user!.copyWith(
          namaLengkap: namaLengkap,
          email: email,
        );
        authProvider.updateUserInProvider(updatedUser);
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Gagal memperbarui profil';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  /// Mengubah password pengguna.
  Future<bool> changePassword({
    required BuildContext context,
    required String currentPassword,
    required String newPassword,
  }) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) return false;

    _setLoadingState();
    try {
      final token = await authProvider.getToken();
      if (token == null) {
        _errorMessage = 'Token tidak ditemukan';
        return false;
      }
      final response = await _apiService.changePassword(
        userId: authProvider.user!.idUsers.toString(),
        token: token,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (response['success']) {
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Gagal mengubah password';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  void _setLoadingState([bool loading = true]) {
    _isLoading = loading;
    notifyListeners();
  }
}
