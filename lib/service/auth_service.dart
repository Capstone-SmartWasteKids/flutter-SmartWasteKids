import 'package:smartwaste/models/user_model.dart';

abstract class AuthService {
  /// Melakukan login dan mengembalikan data user jika berhasil.
  Future<User?> login({required String username, required String password});

  /// Mendaftarkan user baru dan mengembalikan datanya.
  Future<User?> register({
    required String username,
    required String email,
    required String password,
    required String namaLengkap,
  });

  /// Login dengan Google.
  Future<User?> loginWithGoogle({
    required String email,
    required String googleId,
    required String namaLengkap,
  });

  /// Sign in with Google (full flow).
  Future<User?> signInWithGoogle();

  /// Mengeluarkan user dan membersihkan sesi.
  Future<void> logout();

  /// Memeriksa apakah ada user yang tersimpan di local storage.
  Future<bool> isLoggedIn();

  /// Mendapatkan data user yang sedang login dari local storage.
  Future<User?> getCurrentUser();

  /// Forgot password.
  Future<bool> forgotPassword({required String email});

  /// Reset password.
  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });

  /// Gets the current user's token from storage.
  Future<String?> getToken();

  /// Updates the user's profile information.
  Future<User?> updateProfile({
    required String namaLengkap,
    required String email,
    String? fotoProfile,
  });

  /// Changes the user's password.
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  });
}
