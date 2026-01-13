import 'package:flutter/foundation.dart';
import 'package:smartwaste/service/auth_service.dart';
import 'package:smartwaste/models/user_model.dart';

/// Manages the authentication state of the application.
///
/// This provider is responsible for handling user login, registration,
/// logout, and persisting the user session. It communicates with the
/// [AuthService] to perform the actual business logic and does not
/// contain any direct calls to Firebase, APIs, or local storage.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  // --- State Variables ---
  User? _user;
  bool _isLoading =
      true; // Start as true to check for existing session on app start
  bool _isAuthenticated = false;
  String _errorMessage = '';

  // --- Getters for UI ---
  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String get errorMessage => _errorMessage;

  /// Constructor that receives the AuthService instance via dependency injection.
  AuthProvider(this._authService) {
    _loadUserFromStorage();
  }

  /// Checks local storage for an existing user session on initialization.
  Future<void> _loadUserFromStorage() async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      _user = await _authService.getCurrentUser();
      _isAuthenticated = _user != null;
    } catch (e) {
      _errorMessage = 'Gagal memuat sesi pengguna.';
      _isAuthenticated = false;
    } finally {
      _setLoadingState(false);
    }
  }

  /// Attempts to log in a user with their username and password.
  ///
  /// Returns [true] on success, [false] otherwise.
  /// On failure, [errorMessage] will be populated with a reason.
  Future<bool> login(
      {required String username, required String password}) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      _user = await _authService.login(username: username, password: password);
      _isAuthenticated = _user != null;

      if (!_isAuthenticated) {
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

  /// Registers a new user account.
  ///
  /// Returns [true] on successful registration and login, [false] otherwise.
  /// On failure, [errorMessage] will be populated.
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
      _isAuthenticated = _user != null;

      if (!_isAuthenticated) {
        _errorMessage =
            'Registrasi gagal. Mungkin username atau email sudah digunakan.';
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

  /// Logs in a user using their Google account credentials.
  ///
  /// This method triggers the full Google Sign-In flow via the [AuthService].
  /// Returns [true] on success, [false] otherwise.
  Future<bool> loginWithGoogle() async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      // Panggil metode signInWithGoogle dari service
      _user = await _authService.signInWithGoogle();
      _isAuthenticated = _user != null;

      if (!_isAuthenticated) {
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

  // --- METODE BARU UNTUK LUPA PASSWORD ---

  /// Mengirim permintaan lupa password (OTP) ke email pengguna.
  ///
  /// Returns [true] jika OTP berhasil dikirim, [false] sebaliknya.
  /// On failure, [errorMessage] akan diisi dengan alasan.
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

  /// Mereset password pengguna menggunakan kode OTP.
  ///
  /// Returns [true] jika password berhasil direset, [false] sebaliknya.
  /// On failure, [errorMessage] akan diisi dengan alasan.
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

  // --- AKHIR METODE BARU ---

  /// Logs out the current user and clears the session from all services.
  Future<void> logout() async {
    _setLoadingState(true);

    try {
      await _authService.logout();
    } catch (e) {
      // Even if logout fails on the service side, we should clear local state.
      debugPrint('Error during service logout: $e');
    } finally {
      _user = null;
      _isAuthenticated = false;
      _errorMessage = '';
      _setLoadingState(false);
    }
  }

  /// Updates the user object in the provider.
  ///
  /// This is useful when another part of the app (e.g., UserProvider)
  /// updates the user's profile and needs to reflect the changes here.
  void updateUserInProvider(User updatedUser) {
    if (_user?.idUsers == updatedUser.idUsers) {
      _user = updatedUser;
      notifyListeners();
    }
  }

  /// Gets the current user's token from storage.
  Future<String?> getToken() async {
    try {
      return await _authService.getToken();
    } catch (e) {
      return null;
    }
  }

  /// Updates the user's profile information.
  ///
  /// Returns [true] on success, [false] otherwise.
  /// On failure, [errorMessage] will be populated.
  Future<bool> updateProfile({
    required String namaLengkap,
    required String email,
    String? fotoProfile,
  }) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      final updatedUser = await _authService.updateProfile(
        namaLengkap: namaLengkap,
        email: email,
        fotoProfile: fotoProfile,
      );
      if (updatedUser != null) {
        _user = updatedUser;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Gagal memperbarui profil.';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memperbarui profil.';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  /// Changes the user's password.
  ///
  /// Returns [true] on success, [false] otherwise.
  /// On failure, [errorMessage] will be populated.
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      final success = await _authService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      if (!success) {
        _errorMessage = 'Gagal mengubah password.';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat mengubah password.';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  /// Clears any existing error message.
  void clearError() {
    if (_errorMessage.isNotEmpty) {
      _errorMessage = '';
      notifyListeners();
    }
  }

  /// A helper method to set the loading state and notify listeners.
  void _setLoadingState(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }
}
