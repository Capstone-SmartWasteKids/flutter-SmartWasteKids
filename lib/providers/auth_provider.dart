// lib/providers/auth_provider.dart

import 'package:flutter/foundation.dart';
// Tambahkan alias 'as firebase_auth' untuk menghindari konflik nama
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/service/api.dart';

class AuthProvider with ChangeNotifier {
  User? _user; // Ini adalah User dari model kita
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  // Gunakan tipe yang sudah di-alias untuk instance Firebase
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Getters tetap sama
  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null && _token != null;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Login pengguna dan menyimpan data serta token jika berhasil.
  Future<bool> login(
      {required String username, required String password}) async {
    _setLoading(true);
    _setError(null);

    try {
      final response =
          await Api.authService.login(username: username, password: password);
      if (response['success']) {
        final loginResponse = LoginResponse.fromJson(response['data']);
        _user = loginResponse.user;
        _token = loginResponse.token;
        // TODO: Simpan token ke secure storage
        notifyListeners();
        return true;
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

  /// Mendaftarkan pengguna baru.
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

  /// Logout pengguna dari aplikasi, Firebase, dan Google.
  Future<void> logout() async {
    await _auth.signOut();
    await _googleSignIn.signOut();

    _user = null;
    _token = null;
    _errorMessage = null;
    // TODO: Hapus token dari secure storage
    notifyListeners();
  }

  /// Metode untuk login dengan Google.
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _setError(null);

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _setLoading(false);
        return false;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final firebase_auth.AuthCredential credential =
          firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Gunakan tipe yang sudah di-alias
      final firebase_auth.UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      final firebase_auth.User? firebaseUser = userCredential.user;

      if (firebaseUser != null) {
        final response = await Api.authService.loginWithGoogle(
          email: firebaseUser.email!,
          googleId: firebaseUser.uid,
          namaLengkap: firebaseUser.displayName ?? 'Pengguna Google',
        );

        if (response['success']) {
          final loginResponse = LoginResponse.fromJson(response['data']);
          _user = loginResponse.user;
          _token = loginResponse.token;
          notifyListeners();
          return true;
        } else {
          await _auth.signOut();
          await _googleSignIn.signOut();
          _setError(
              response['message'] ?? 'Gagal login dengan Google di server');
          return false;
        }
      }
      return false;
    } catch (e) {
      _setError('Terjadi kesalahan saat login dengan Google: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    _googleSignIn.disconnect();
    super.dispose();
  }
}
