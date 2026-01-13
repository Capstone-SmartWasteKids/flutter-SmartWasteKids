import 'package:smartwaste/models/user_model.dart';

abstract class UserService {
  /// Mengambil data profil user berdasarkan ID.
  Future<User?> getProfile(String userId);

  /// Memperbarui profil user.
  Future<User?> updateProfile({
    required String userId,
    required String namaLengkap,
    required String email,
  });

  /// Mengubah password user.
  Future<bool> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });
}