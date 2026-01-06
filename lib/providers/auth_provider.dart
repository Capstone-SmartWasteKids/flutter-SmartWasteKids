import 'package:flutter/material.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/core/storage/storage_service.dart';
import 'package:smartwaste/service/auth_service.dart';
import 'package:smartwaste/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  User? _user;
  bool _isLoading = false;  
  String? _errorMessage;
  bool _isAuthenticated = false;

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;

  // Initialize auth state
  Future<void> init() async {
    await _checkAuthStatus();
  }

  // Check if user is authenticated
  Future<void> _checkAuthStatus() async {
    try {
      final isLoggedIn = await StorageService.isLoggedIn();

      if (isLoggedIn) {
        final userData = await StorageService.getUserData();
        final token = await StorageService.getToken();

        if (userData['userId'] != null && token != null) {
          // Get user profile from API
          final response = await _apiService.getUserProfile(
            userId: userData['userId']!,
            token: token,
          );

          if (response['success']) {
            _user = User.fromJson(response['data']);
            _isAuthenticated = true;
          } else {
            // Token might be expired, clear storage
            await StorageService.clearAll();
            _isAuthenticated = false;
          }
        } else {
          _isAuthenticated = false;
        }
      } else {
        _isAuthenticated = false;
      }

      notifyListeners();
    } catch (e) {
      print('Error checking auth status: $e');
      _isAuthenticated = false;
      notifyListeners();
    }
  }

  // Login with username and password
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await _apiService.loginUser(
        username: username,
        password: password,
      );

      if (response['success']) {
        final data = response['data'];

        // Save user data to storage
        if (data['id'] != null) {
          await StorageService.saveUserData(
            userId: data['id'].toString(),
            userName: data['nama_lengkap'] ?? '',
            userEmail: data['email'] ?? '',
          );

          // Save token if available
          if (data['token'] != null) {
            await StorageService.saveToken(data['token']);
          }

          // Update user object
          _user = User.fromJson(data);
          _isAuthenticated = true;
          notifyListeners();
          return true;
        } else {
          _errorMessage = 'Invalid user data received';
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = response['message'] ?? 'Login failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login error: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Login with Google
  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      // Sign in with Google
      final googleUser = await AuthService.signInWithGoogle();

      if (googleUser == null) {
        _errorMessage = 'Google sign in cancelled';
        notifyListeners();
        return false;
      }

      // Send Google credentials to API
      final response = await _apiService.loginWithGoogle(
        email: googleUser.email,
        googleId: googleUser.id,
        namaLengkap: googleUser.displayName ?? 'Google User',
      );

      if (response['success']) {
        final data = response['data'];

        // Save user data to storage
        if (data['id'] != null) {
          await StorageService.saveUserData(
            userId: data['id'].toString(),
            userName: data['nama_lengkap'] ?? '',
            userEmail: googleUser.email,
          );

          // Save token if available
          if (data['token'] != null) {
            await StorageService.saveToken(data['token']);
          }

          // Update user object
          _user = User.fromJson(data);
          _isAuthenticated = true;
          notifyListeners();
          return true;
        } else {
          _errorMessage = 'Invalid user data received';
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = response['message'] ?? 'Google login failed';
        await AuthService.signOutGoogle();
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Google login error: $e';
      await AuthService.signOutGoogle();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Register a new user
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String namaLengkap,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await _apiService.registerUser(
        username: username,
        email: email,
        password: password,
        namaLengkap: namaLengkap,
      );

      if (response['success']) {
        // Registration successful, now login
        return await login(username: username, password: password);
      } else {
        _errorMessage = response['message'] ?? 'Registration failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Registration error: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Forgot password
  Future<bool> forgotPassword({required String email}) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await _apiService.forgotPassword(email: email);

      if (response['success']) {
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Failed to send reset code';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Forgot password error: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Reset password
  Future<bool> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await _apiService.resetPassword(
        email: email,
        otpCode: otpCode,
        newPassword: newPassword,
      );

      if (response['success']) {
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Failed to reset password';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Reset password error: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      // Sign out from Google if signed in
      if (await AuthService.isSignedInWithGoogle()) {
        await AuthService.signOutGoogle();
      }

      // Clear storage
      await StorageService.clearAll();

      // Reset state
      _user = null;
      _isAuthenticated = false;
      notifyListeners();
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  // Update user profile
  Future<bool> updateProfile(Map<String, dynamic> userData) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final token = await StorageService.getToken();

      if (token == null || _user == null) {
        _errorMessage = 'User not authenticated';
        notifyListeners();
        return false;
      }

      final response = await _apiService.updateUserProfile(
        userId: _user!.id.toString(),
        token: token,
        userData: userData,
      );

      if (response['success']) {
        // Update user object
        _user = User.fromJson(response['data']);

        // Update storage
        await StorageService.saveUserData(
          userId: _user!.id.toString(),
          userName: _user!.namaLengkap,
          userEmail: _user!.email,
        );

        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Failed to update profile';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Update profile error: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
