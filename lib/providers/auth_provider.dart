// lib/providers/auth_provider.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/service/api.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Getters
  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated {
    print('AuthProvider Debug: isAuthenticated check');
    print('  -> _user is null: ${_user == null}');
    print('  -> _token is null: ${_token == null}');
    final isAuth = _user != null && _token != null && _token!.isNotEmpty;
    print('  -> Result: $isAuth');
    return isAuth;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// --- PERBAIKAN: Menambahkan parameter untuk navigasi ---
  Future<bool> login({
    required String username,
    required String password,
    BuildContext? context, // Tambahkan BuildContext
    VoidCallback? onSuccess, // Tambahkan callback untuk sukses
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final response =
          await Api.authService.login(username: username, password: password);
      if (response['success']) {
        final loginResponse = LoginResponse.fromJson(response['data']);
        if (loginResponse.user != null &&
            loginResponse.token != null &&
            loginResponse.token!.isNotEmpty) {
          _user = loginResponse.user;
          _token = loginResponse.token;
          print('AuthProvider: Login successful. User: ${_user?.username}');
          notifyListeners();

          // --- PERBAIKAN: Panggil callback jika ada ---
          if (onSuccess != null) {
            onSuccess();
          }
          return true;
        } else {
          _setError('Login berhasil tetapi data dari server tidak lengkap.');
          return false;
        }
      } else {
        _setError(response['message'] ?? 'Login gagal');
        return false;
      }
    } catch (e) {
      _setError('Terjadi kesalahan: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// --- PERBAIKAN: Lakukan hal yang sama untuk signInWithGoogle ---
  Future<bool> signInWithGoogle({
    BuildContext? context,
    VoidCallback? onSuccess,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      print('AuthProvider: Starting Google sign-in process...');

      // Step 1: Check if Google Sign-In is available
      final bool isAvailable = await _googleSignIn.isSignedIn();
      print('AuthProvider: Google Sign-In available: $isAvailable');

      // Step 2: Sign in with Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        print('AuthProvider: Google sign-in was cancelled by user.');
        _setError('Login Google dibatalkan oleh pengguna');
        return false;
      }

      print('AuthProvider: Google user signed in: ${googleUser.email}');

      // Step 3: Get authentication tokens
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      print('AuthProvider: Got authentication tokens');

      // Step 4: Create Firebase credential
      final firebase_auth.AuthCredential credential =
          firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Step 5: Sign in to Firebase
      final firebase_auth.UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      final firebase_auth.User? firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        print('AuthProvider: Firebase user is null');
        _setError('Gagal mendapatkan data pengguna dari Google');
        return false;
      }

      print('AuthProvider: Firebase user authenticated: ${firebaseUser.email}');

      // Step 6: Send data to backend
      print('AuthProvider: Sending login request to backend...');
      final response = await Api.authService.loginWithGoogle(
        email: firebaseUser.email!,
        googleId: firebaseUser.uid,
        namaLengkap: firebaseUser.displayName ?? 'Pengguna Google',
      );

      print('AuthProvider: Backend response: ${response['success']}');

      if (response['success']) {
        final loginResponse = LoginResponse.fromJson(response['data']);
        if (loginResponse.user != null && loginResponse.token != null) {
          _user = loginResponse.user;
          _token = loginResponse.token;
          print(
              'AuthProvider: Google sign-in successful. User: ${_user?.username}');
          notifyListeners();

          // --- PERBAIKAN: Panggil callback jika ada ---
          if (onSuccess != null) {
            onSuccess();
          }
          return true;
        } else {
          print('AuthProvider: Login response missing user or token data');
          _setError(
              'Login Google berhasil tetapi data dari server tidak lengkap.');
          await _auth.signOut();
          return false;
        }
      } else {
        print('AuthProvider: Backend login failed: ${response['message']}');
        await _auth.signOut();
        await _googleSignIn.signOut();
        _setError(response['message'] ?? 'Gagal login dengan Google di server');
        return false;
      }
    } catch (e) {
      print('AuthProvider: Exception during Google sign-in: $e');
      _setError('Terjadi kesalahan saat login dengan Google: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// --- Metode lainnya tetap sama ---
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String namaLengkap,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await Api.authService.register(
        username: username,
        email: email,
        password: password,
        namaLengkap: namaLengkap,
      );
      if (response['success']) {
        notifyListeners();
        return true;
      } else {
        _setError(response['message'] ?? 'Registrasi gagal');
        return false;
      }
    } catch (e) {
      _setError('Terjadi kesalahan: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    print('AuthProvider: Logging out...');
    await _auth.signOut();
    await _googleSignIn.signOut();

    _user = null;
    _token = null;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    print('AuthProvider: Disposing provider.');
    _googleSignIn.disconnect();
    super.dispose();
  }
}
