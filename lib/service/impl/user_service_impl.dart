import 'package:smartwaste/service/user_service.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/models/user_model.dart';

class UserServiceImpl implements UserService {
  final ApiService _apiService;

  UserServiceImpl({required ApiService apiService}) : _apiService = apiService;

  @override
  Future<User?> getProfile(String userId) async {
    try {
      final response = await _apiService.getUserProfile(userId: userId, token: 'dummy_token');
      if (response['success']) {
        return User.fromJson(response['data']);
      }
      return null;
    } catch (e) {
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
      final response = await _apiService.updateUserProfile(
        userId: userId,
        token: 'dummy_token',
        userData: {'nama_lengkap': namaLengkap, 'email': email},
      );
      if (response['success']) {
        return User.fromJson(response['data']);
      }
      return null;
    } catch (e) {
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
      final response = await _apiService.changePassword(
        userId: userId,
        token: 'dummy_token',
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return response['success'] ?? false;
    } catch (e) {
      return false;
    }
  }
}