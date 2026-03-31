import 'package:flutter/foundation.dart';
import 'package:smartwaste/service/user_service.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/core/storage/storage_service.dart';
import 'package:smartwaste/models/user_model.dart';

class UserServiceImpl implements UserService {
  final ApiService _apiService;

  UserServiceImpl({required ApiService apiService}) : _apiService = apiService;

  @override
  Future<User?> getProfile(String userId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return null;

      final response = await _apiService.getUserProfile(
        userId: userId,
        token: token,
      );

      if (response['success'] == true && response['data'] != null) {
        return User.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      debugPrint('getProfile error: $e');
      return null;
    }
  }

  @override
  Future<User?> updateProfile({
    required String userId,
    required String namaLengkap,
    required String email,
  }) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return null;

      final response = await _apiService.updateUserProfile(
        userId: userId,
        token: token,
        userData: {
          'nama_lengkap': namaLengkap,
          'email': email,
        },
      );

      if (response['success'] == true && response['data'] != null) {
        return User.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      debugPrint('updateProfile error: $e');
      return null;
    }
  }

  @override
  Future<bool> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return false;

      final response = await _apiService.changePassword(
        userId: userId,
        token: token,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      return response['success'] == true;
    } catch (e) {
      debugPrint('changePassword error: $e');
      return false;
    }
  }
}
