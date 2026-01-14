import 'package:flutter/foundation.dart';
import 'package:smartwaste/service/auth_service.dart';
import 'package:smartwaste/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartwaste/core/storage/storage_service.dart';

/// Manages authentication state and token storage
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  User? _user;
  bool _isLoading = true;
  bool _isAuthenticated = false;
  String _errorMessage = '';
  String? _token; // <-- token disimpan di class
// Tambahkan ini di dalam class AuthProvider
  void setUser(User updatedUser) {
    _user = updatedUser;
    notifyListeners();
  }

  // --- Getters ---
  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String get errorMessage => _errorMessage;
  String? get token => _token;

  AuthProvider(this._authService) {
    _loadUserFromStorage();
  }

  /// Menyimpan token di class dan SharedPreferences
  Future<void> _saveToken(String token) async {
    _token = token; // simpan di class
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<String?> getToken() async {
    // kalau token sudah ada di memory, pakai itu
    if (_token != null) return _token;

    // ambil dari SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  /// Load user dan token dari storage saat app start
  Future<void> _loadUserFromStorage() async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      _user = await _authService.getCurrentUser();
      _token = await _authService.getToken();

      // fallback: ambil dari SharedPreferences
      if (_token == null) {
        final prefs = await SharedPreferences.getInstance();
        _token = prefs.getString('auth_token');
      }

      _isAuthenticated = _user != null && _token != null;
    } catch (e) {
      _errorMessage = 'Gagal memuat sesi pengguna.';
      _isAuthenticated = false;
    } finally {
      _setLoadingState(false);
    }
  }

  /// Register user
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String namaLengkap,
  }) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      _user = await _authService.register(
        username: username,
        email: email,
        password: password,
        namaLengkap: namaLengkap,
      );

      if (_user != null) {
        // Ambil token dari service
        final token = await _authService.getToken();
        if (token != null) await _saveToken(token);

        _isAuthenticated = true;
      } else {
        _isAuthenticated = false;
        _errorMessage =
            'Registrasi gagal. Username atau email mungkin sudah digunakan.';
      }

      return _isAuthenticated;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat registrasi. Silakan coba lagi.';
      _isAuthenticated = false;
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  /// Login username/password
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      _user = await _authService.login(username: username, password: password);

      if (_user != null) {
        // Ambil token dari service
        final token = await _authService.getToken();
        if (token != null) await _saveToken(token);

        _isAuthenticated = true;
      } else {
        _isAuthenticated = false;
        _errorMessage = 'Username atau password salah.';
      }

      return _isAuthenticated;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat login. Silakan coba lagi.';
      _isAuthenticated = false;
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  /// Login dengan Google
  Future<bool> loginWithGoogle() async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      _user = await _authService.signInWithGoogle();

      if (_user != null) {
        final token = await _authService.getToken();
        if (token != null) await _saveToken(token);
        _isAuthenticated = true;
      } else {
        _isAuthenticated = false;
        _errorMessage = 'Login dengan Google dibatalkan atau gagal.';
      }

      return _isAuthenticated;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat login dengan Google.';
      _isAuthenticated = false;
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  /// Logout
  Future<void> logout() async {
    _setLoadingState(true);

    try {
      await _authService.logout();
    } catch (e) {
      debugPrint('Error during service logout: $e');
    } finally {
      _user = null;
      _isAuthenticated = false;
      _errorMessage = '';
      _token = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');

      _setLoadingState(false);
    }
  }

  /// Update profile pengguna
  Future<bool> updateProfile({
    required String namaLengkap,
    required String email,
    dynamic profileImage, // bisa File atau String URL
  }) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      // Ambil token dari provider atau storage
      String? token = _token;
      if (token == null) {
        token = await getToken();
        if (token == null) {
          _errorMessage = 'Token tidak ditemukan.';
          return false;
        }
        _token = token; // simpan ke provider
      }

      // Ambil ID user saat ini
      final userId = _user?.idUsers.toString() ?? await _getCurrentUserId();
      if (userId == null) {
        _errorMessage = 'Data pengguna tidak ditemukan.';
        return false;
      }

      // Panggil API untuk update profile
      final updatedUser = await _authService.updateProfile(
        namaLengkap: namaLengkap,
        email: email,
        fotoProfile: profileImage is String ? profileImage : null,
      );

      if (updatedUser != null) {
        _user = updatedUser;
        notifyListeners();

        // Simpan session terbaru di storage
        await StorageService.saveUserData(
          userId: updatedUser.idUsers.toString(),
          userName: updatedUser.username,
          namaLengkap: updatedUser.namaLengkap,
          userEmail: updatedUser.email,
          role: updatedUser.role,
          currentLevel: updatedUser.currentLevel,
          fotoProfile: updatedUser.fotoProfile,
        );

        return true;
      } else {
        _errorMessage = 'Gagal memperbarui profil.';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memperbarui profil: $e';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  Future<bool> forgotPassword({required String email}) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      final success = await _authService.forgotPassword(email: email);
      if (!success) {
        _errorMessage = 'Gagal mengirim kode OTP. Periksa email Anda.';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      final success = await _authService.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
      if (!success) {
        _errorMessage = 'Kode OTP salah atau tidak valid.';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat mereset password.';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  /// Ubah password pengguna
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      // Ambil token dari provider atau storage
      String? token = _token;
      if (token == null) {
        token = await getToken();
        if (token == null) {
          _errorMessage = 'Token tidak ditemukan.';
          return false;
        }
        _token = token; // simpan ke provider
      }

      // Ambil ID user saat ini
      final userId = _user?.idUsers.toString() ?? await _getCurrentUserId();
      if (userId == null) {
        _errorMessage = 'Data pengguna tidak ditemukan.';
        return false;
      }

      // Panggil API untuk ubah password
      final success = await _authService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      if (!success) _errorMessage = 'Gagal mengubah password.';
      return success;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat mengubah password: $e';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  Future<User?> getCurrentUser() async {
    if (_user != null) return _user; // kalau sudah ada di provider, kembalikan
    try {
      final userData = await StorageService.getUserData();
      if (userData != null) {
        return User.fromJson(userData);
      }
      return null;
    } catch (e) {
      debugPrint("Error getting current user from storage: $e");
      return null;
    }
  }

  /// Helper untuk mendapatkan ID user saat ini jika _user null
  Future<String?> _getCurrentUserId() async {
    final currentUser = await getCurrentUser();
    return currentUser?.idUsers.toString();
  }

  void clearError() {
    if (_errorMessage.isNotEmpty) {
      _errorMessage = '';
      notifyListeners();
    }
  }

  void _setLoadingState(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }
}
