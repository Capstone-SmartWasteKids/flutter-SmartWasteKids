import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class ApiService {
  // =========================
  // HEADER HELPER
  // =========================
  static Map<String, String> _headers({String? token}) => {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };

  // =========================
  // AUTH
  // =========================

  static Future<Map<String, dynamic>> loginUser({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.login),
      headers: _headers(),
      body: jsonEncode({
        "username": username,
        "password": password,
      }),
    );

    return _handle(response);
  }

  static Future<Map<String, dynamic>> registerUser({
    required String username,
    required String password,
    required String email,
    String? namaLengkap,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.register),
      headers: _headers(),
      body: jsonEncode({
        "username": username,
        "password": password,
        "email": email,
        if (namaLengkap != null) "nama_lengkap": namaLengkap,
      }),
    );

    return _handle(response);
  }

  // =========================
  // USER
  // =========================

  static Future<Map<String, dynamic>> getUser(
    String userId,
    String token,
  ) async {
    final response = await http.get(
      Uri.parse(ApiConstants.user(userId)),
      headers: _headers(token: token),
    );

    return _handle(response);
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String userId,
    required String token,
    String? namaLengkap,
    String? username,
  }) async {
    final response = await http.put(
      Uri.parse(ApiConstants.updateProfile(userId)),
      headers: _headers(token: token),
      body: jsonEncode({
        if (namaLengkap != null) "nama_lengkap": namaLengkap,
        if (username != null) "username": username,
      }),
    );

    return _handle(response);
  }

  // =========================
  // WASTE
  // =========================

  static Future<Map<String, dynamic>> getWasteCategories() async {
    final response = await http.get(
      Uri.parse(ApiConstants.wasteCategories),
    );

    return _handle(response);
  }

  // =========================
  // RESPONSE HANDLER
  // =========================

  static Map<String, dynamic> _handle(http.Response response) {
    final decoded = jsonDecode(response.body);
    return {
      "success": response.statusCode >= 200 && response.statusCode < 300,
      "statusCode": response.statusCode,
      "data": decoded,
    };
  }
}
