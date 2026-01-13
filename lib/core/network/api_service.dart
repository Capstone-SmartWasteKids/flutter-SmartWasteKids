// lib/core/network/api_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:smartwaste/constants/api_constants.dart';
import 'package:smartwaste/core/network/network_exceptions.dart';

class ApiService {
  static const int _timeoutSeconds = 30;

  Future<Map<String, dynamic>> _makeRequest({
    required String url,
    required String method,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final request = http.Request(method, Uri.parse(url));

      // Set headers
      request.headers.addAll({
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        ...?headers,
      });

      // Add authorization token if required
      if (requiresAuth) {
        // This will be implemented in AuthProvider
        // final token = await StorageService.getToken();
        // request.headers.addAll({'Authorization': 'Bearer $token'});
      }

      // Add body if provided
      if (body != null) {
        request.body = jsonEncode(body);
      }

      // Send request
      final streamedResponse = await request.send().timeout(
            const Duration(seconds: _timeoutSeconds),
          );

      // Get response
      final response = await http.Response.fromStream(streamedResponse);

      // Handle response
      return _handleResponse(response);
    } on SocketException {
      throw NetworkException('No Internet connection');
    } on HttpException {
      throw NetworkException('Couldn\'t find the post');
    } on FormatException {
      throw NetworkException('Bad response format');
    } catch (e) {
      throw NetworkException('Unexpected error: $e');
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final responseBody =
        response.body.isNotEmpty ? jsonDecode(response.body) : {};

    if (statusCode >= 200 && statusCode < 300) {
      return {
        'success': true,
        'data': responseBody,
        'status_code': statusCode,
      };
    } else {
      return {
        'success': false,
        'data': responseBody,
        'status_code': statusCode,
        'message': responseBody['message'] ?? 'Request failed',
      };
    }
  }

  // Auth endpoints
  Future<Map<String, dynamic>> loginUser({
    required String username,
    required String password,
  }) async {
    return _makeRequest(
      url: ApiConstants.login,
      method: 'POST',
      body: {
        'username': username,
        'password': password,
      },
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> registerUser({
    required String username,
    required String email,
    required String password,
    required String namaLengkap,
  }) async {
    return _makeRequest(
      url: ApiConstants.register,
      method: 'POST',
      body: {
        'username': username,
        'email': email,
        'password': password,
        'nama_lengkap': namaLengkap,
      },
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> loginWithGoogle({
    required String email,
    required String googleId,
    required String namaLengkap,
  }) async {
    return _makeRequest(
      url: ApiConstants.loginWithGoogle,
      method: 'POST',
      body: {
        'email': email,
        'google_id': googleId,
        'nama_lengkap': namaLengkap,
      },
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    return _makeRequest(
      url: ApiConstants.forgotPassword,
      method: 'POST',
      body: {
        'email': email,
      },
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    return _makeRequest(
      url: ApiConstants.resetPassword,
      method: 'POST',
      body: {
        'email': email,
        'otp': otpCode,
        'new_password': newPassword,
      },
      requiresAuth: false,
    );
  }

  // User endpoints
  Future<Map<String, dynamic>> getUserProfile({
    required String userId,
    required String token,
  }) async {
    return _makeRequest(
      url: '${ApiConstants.getUserProfile}?user_id=$userId',
      method: 'GET',
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<Map<String, dynamic>> updateUserProfile({
    required String userId,
    required String token,
    required Map<String, dynamic> userData,
  }) async {
    return _makeRequest(
      url: ApiConstants.updateUserProfile,
      method: 'PUT',
      headers: {'Authorization': 'Bearer $token'},
      body: {
        'user_id': userId,
        ...userData,
      },
    );
  }

  Future<Map<String, dynamic>> getUserActivities({
    required String userId,
    required String token,
  }) async {
    return _makeRequest(
      url: '${ApiConstants.getUserActivities}?user_id=$userId',
      method: 'GET',
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  // Waste endpoints
  Future<Map<String, dynamic>> getWasteCategories() async {
    return _makeRequest(
      url: ApiConstants.getWasteCategories,
      method: 'GET',
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> getWasteItems({String? categoryId}) async {
    String url = ApiConstants.getWasteItems;
    if (categoryId != null) {
      url += '?category_id=$categoryId';
    }
    return _makeRequest(
      url: url,
      method: 'GET',
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> getWasteByLabel({
    required String modelLabel,
  }) async {
    return _makeRequest(
      url: '${ApiConstants.getWasteByLabel}?label=$modelLabel',
      method: 'GET',
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> logActivity({
    required String userId,
    required String token,
    required int wasteId,
  }) async {
    return _makeRequest(
      url: ApiConstants.logActivity,
      method: 'POST',
      headers: {'Authorization': 'Bearer $token'},
      body: {
        'user_id': userId,
        'waste_id': wasteId,
      },
    );
  }

  // Achievement endpoints
  Future<Map<String, dynamic>> getAchievements() async {
    return _makeRequest(
      url: ApiConstants.getAchievements,
      method: 'GET',
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> getUserAchievements({
    required String userId,
    required String token,
  }) async {
    return _makeRequest(
      url: '${ApiConstants.getUserAchievements}?user_id=$userId',
      method: 'GET',
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<Map<String, dynamic>> unlockAchievement({
    required String userId,
    required String token,
    required int achievementId,
  }) async {
    return _makeRequest(
      url: ApiConstants.unlockAchievement,
      method: 'POST',
      headers: {'Authorization': 'Bearer $token'},
      body: {
        'user_id': userId,
        'achievement_id': achievementId,
      },
    );
  }

  // Bin endpoints
  Future<Map<String, dynamic>> getBins() async {
    return _makeRequest(
      url: ApiConstants.getBins,
      method: 'GET',
      requiresAuth: false,
    );
  }

  // Education endpoints
  Future<Map<String, dynamic>> getEducationContents() async {
    return _makeRequest(
      url: ApiConstants.getEducationContents,
      method: 'GET',
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> getEducationContentById({
    required String id,
  }) async {
    return _makeRequest(
      url: ApiConstants.getEducationContentById(id),
      method: 'GET',
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> getEducationByCategory({
    required String category,
  }) async {
    return _makeRequest(
      url: ApiConstants.getEducationByCategory(category),
      method: 'GET',
      requiresAuth: false,
    );
  }

  // --- METODE YANG TELAH DIPERBAIKI ---

  // Upload profile photo
  Future<Map<String, dynamic>> uploadProfilePhoto({
    required String userId,
    required String token,
    required File imageFile,
  }) async {
    try {
      // Buat request multipart untuk upload file
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConstants.uploadProfilePhoto),
      );

      // Tambahkan header otorisasi
      request.headers['Authorization'] = 'Bearer $token';

      // Tambahkan user_id ke field form
      request.fields['user_id'] = userId;

      // Tambahkan file ke request
      // 'photo' adalah key yang diharapkan oleh server
      request.files
          .add(await http.MultipartFile.fromPath('photo', imageFile.path));

      // Kirim request
      var streamedResponse = await request.send().timeout(
            const Duration(seconds: _timeoutSeconds),
          );

      // Dapatkan response
      var response = await http.Response.fromStream(streamedResponse);

      // Gunakan _handleResponse yang sudah ada untuk memproses response
      return _handleResponse(response);
    } on SocketException {
      return {
        'success': false,
        'message': 'No Internet connection',
      };
    } on HttpException {
      return {
        'success': false,
        'message': 'Couldn\'t find the server',
      };
    } on FormatException {
      return {
        'success': false,
        'message': 'Bad response format',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Unexpected error: $e',
      };
    }
  }

  // Change password
  Future<Map<String, dynamic>> changePassword({
    required String userId,
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    return _makeRequest(
      url: ApiConstants.userPassword(userId),
      method: 'PUT',
      headers: {'Authorization': 'Bearer $token'},
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }

  // Link Google account
  Future<Map<String, dynamic>> linkGoogleAccount({
    required String userId,
    required String token,
    required String email,
    required String googleId,
  }) async {
    return _makeRequest(
      url: ApiConstants.linkGoogle(userId),
      method: 'POST',
      headers: {'Authorization': 'Bearer $token'},
      body: {
        'email': email,
        'google_id': googleId,
      },
    );
  }

  // Unlink Google account
  Future<Map<String, dynamic>> unlinkGoogleAccount({
    required String userId,
    required String token,
  }) async {
    return _makeRequest(
      url: ApiConstants.unlinkGoogle(userId),
      method: 'POST',
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  // --- METODE BARU UNTUK FITUR TAMBAHAN ---

  // History endpoints
  Future<Map<String, dynamic>> getHistoryWaste({
    required String userId,
    required String token,
  }) async {
    return _makeRequest(
      url: '${ApiConstants.getHistoryWaste}?user_id=$userId',
      method: 'GET',
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<Map<String, dynamic>> addHistoryWaste({
    required String userId,
    required String token,
    required int wasteId,
    required int categoryId,
    int jumlah = 1,
  }) async {
    return _makeRequest(
      url: ApiConstants.getHistoryWaste,
      method: 'POST',
      headers: {'Authorization': 'Bearer $token'},
      body: {
        'user_id': userId,
        'waste_id': wasteId,
        'category_id': categoryId,
        'jumlah': jumlah,
      },
    );
  }

  // Level endpoints
  Future<Map<String, dynamic>> getLevels() async {
    return _makeRequest(
      url: ApiConstants.getLevels,
      method: 'GET',
      requiresAuth: false,
    );
  }

  Future<Map<String, dynamic>> getUserLevel({
    required String userId,
    required String token,
  }) async {
    return _makeRequest(
      url: ApiConstants.getUserLevel(userId),
      method: 'GET',
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  // Activity endpoints
  Future<Map<String, dynamic>> getActivity({
    String? userId,
    required String token,
  }) async {
    String url = ApiConstants.activity;
    if (userId != null) {
      url += '?user_id=$userId';
    }
    return _makeRequest(
      url: url,
      method: 'GET',
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  // Leaderboard endpoint
  Future<Map<String, dynamic>> getLeaderboard({
    required String userId,
    required String token,
  }) async {
    return _makeRequest(
      url: '${ApiConstants.leaderboard}?user_id=$userId',
      method: 'GET',
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  // Predict waste endpoint
  Future<Map<String, dynamic>> predictWaste({
    required File imageFile,
    required String token,
  }) async {
    try {
      // Buat request multipart untuk upload file
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConstants.predictWaste),
      );

      // Tambahkan header otorisasi
      request.headers['Authorization'] = 'Bearer $token';

      // Tambahkan file ke request
      // 'image' adalah key yang diharapkan oleh server
      request.files
          .add(await http.MultipartFile.fromPath('image', imageFile.path));

      // Kirim request
      var streamedResponse = await request.send().timeout(
            const Duration(seconds: _timeoutSeconds),
          );

      // Dapatkan response
      var response = await http.Response.fromStream(streamedResponse);

      // Gunakan _handleResponse yang sudah ada untuk memproses response
      return _handleResponse(response);
    } on SocketException {
      return {
        'success': false,
        'message': 'No Internet connection',
      };
    } on HttpException {
      return {
        'success': false,
        'message': 'Couldn\'t find the server',
      };
    } on FormatException {
      return {
        'success': false,
        'message': 'Bad response format',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Unexpected error: $e',
      };
    }
  }
}
