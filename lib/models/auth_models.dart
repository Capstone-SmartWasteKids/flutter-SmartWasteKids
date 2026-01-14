// lib/models/auth_models.dart

import 'user_models.dart';

class LoginResponse {
  final User user;
  final String token;

  LoginResponse({required this.user, required this.token});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      user: User.fromJson(json['user']),
      token: json['token'] ?? '',
    );
  }
}

class RegisterResponse {
  final String message;
  final User? user; // Bisa null jika perlu verifikasi lebih lanjut

  RegisterResponse({required this.message, this.user});

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      message: json['message'] ?? 'Registrasi berhasil',
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}