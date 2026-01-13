import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:smartwaste/service/auth_service.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/core/storage/storage_service.dart';
import 'package:smartwaste/models/user_model.dart' as model;

/// Implementasi dari [AuthService] yang menangani logika bisnis autentikasi.
///
/// Kelas ini berkomunikasi dengan Firebase untuk autentikasi Google,
/// dengan ApiService untuk sinkronisasi data dengan backend, dan dengan
/// StorageService untuk menyimpan sesi pengguna secara lokal.
class AuthServiceImpl implements AuthService {
  final ApiService _apiService;
  final StorageService _storageService;

  // Instance untuk Firebase Authentication
  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;
  // Instance untuk Google Sign-In
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthServiceImpl(
      {required ApiService apiService, required StorageService storageService})
      : _apiService = apiService,
        _storageService = storageService;

  @override
  Future<model.User?> login(
      {required String username, required String password}) async {
    try {
      final response =
          await _apiService.loginUser(username: username, password: password);
      if (response['success']) {
        final user = model.User.fromJson(response['data']);
        await _saveUserSession(user);
        return user;
      }
      return null;
    } catch (e) {
      // Gunakan logger untuk production, print hanya untuk debugging
      print("Error during standard login: $e");
      return null;
    }
  }

  @override
  Future<model.User?> register({
    required String username,
    required String email,
    required String password,
    required String namaLengkap,
  }) async {
    try {
      final response = await _apiService.registerUser(
        username: username,
        email: email,
        password: password,
        namaLengkap: namaLengkap,
      );
      if (response['success']) {
        final user = model.User.fromJson(response['data']);
        await _saveUserSession(user);
        return user;
      }
      return null;
    } catch (e) {
      print("Error during registration: $e");
      return null;
    }
  }

  @override
  Future<model.User?> loginWithGoogle({
    required String email,
    required String googleId,
    required String namaLengkap,
  }) async {
    // Metode ini tidak lagi digunakan secara langsung.
    // Logika telah dipindahkan ke signInWithGoogle untuk menangani alur lengkap.
    throw UnimplementedError(
        "Gunakan signInWithGoogle() untuk alur login Google yang lengkap.");
  }

  /// Menangani seluruh alur login dengan Google, dari UI hingga sinkronisasi backend.
  @override
  Future<model.User?> signInWithGoogle() async {
    try {
      // 1. Tampilkan pilihan akun Google kepada pengguna.
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // Pengguna menutup dialog pemilihan akun.
        return null;
      }

      // 2. Dapatkan detail autentikasi dari akun Google yang dipilih.
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // 3. Buat kredensial baru untuk Firebase.
      final auth.AuthCredential credential = auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Gunakan kredensial untuk masuk ke Firebase.
      final auth.UserCredential userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final auth.User? firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        // Gagal masuk ke Firebase setelah mendapatkan kredensial.
        return null;
      }

      // 5. Kirim data pengguna dari Firebase ke backend kita untuk disinkronisasi.
      // Kami menggunakan UID Firebase sebagai `google_id` yang unik.
      final response = await _apiService.loginWithGoogle(
        email: firebaseUser.email!,
        googleId: firebaseUser.uid,
        namaLengkap: firebaseUser.displayName ?? 'Pengguna Google',
      );

      if (response['success']) {
        // Sinkronisasi dengan backend berhasil.
        final appUser = model.User.fromJson(response['data']);
        await _saveUserSession(appUser);
        return appUser;
      } else {
        // Sinkronisasi gagal. Kita harus logout dari Firebase untuk menjaga konsistensi.
        print("Backend sync failed: ${response['message']}");
        await _firebaseAuth.signOut();
        await _googleSignIn.signOut();
        return null;
      }
    } catch (e) {
      // Tangani error yang tidak terduga (misalnya, masalah jaringan).
      print("Error during Google Sign-In: $e");
      // Pastikan untuk logout dari semua layanan jika terjadi error.
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      // Logout dari penyimpanan lokal
      await StorageService.clearUserData();
    } catch (e) {
      print("Error clearing local storage on logout: $e");
    }

    try {
      // Logout dari Firebase
      await _firebaseAuth.signOut();
    } catch (e) {
      print("Error signing out from Firebase on logout: $e");
    }

    try {
      // Logout dari Google Sign-In
      await _googleSignIn.signOut();
    } catch (e) {
      print("Error signing out from Google on logout: $e");
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return await StorageService.isLoggedIn();
  }

  @override
  Future<model.User?> getCurrentUser() async {
    try {
      final userData = await StorageService.getUserData();
      if (userData != null) {
        return model.User.fromJson(userData);
      }
      return null;
    } catch (e) {
      print("Error getting current user from storage: $e");
      return null;
    }
  }

  @override
  Future<bool> forgotPassword({required String email}) async {
    try {
      final response = await _apiService.forgotPassword(email: email);
      return response['success'] ?? false;
    } catch (e) {
      print("Error during forgot password request: $e");
      return false;
    }
  }

  @override
  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final response = await _apiService.resetPassword(
        email: email,
        otpCode:
            otp, // Menggunakan 'otp' dari parameter, tetapi API mengharapkan 'otpCode'
        newPassword: newPassword,
      );
      return response['success'] ?? false;
    } catch (e) {
      print("Error during password reset: $e");
      return false;
    }
  }

  /// Metode pembantu untuk menyimpan data pengguna ke penyimpanan lokal.
  Future<void> _saveUserSession(model.User user) async {
    await StorageService.saveUserData(
      userId: user.idUsers.toString(),
      userName: user.username,
      namaLengkap: user.namaLengkap,
      userEmail: user.email,
      role: user.role,
      currentLevel: user.currentLevel,
      fotoProfile: user.fotoProfile,
    );
    // Jika backend Anda mengembalikan token JWT, simpan di sini
    // await _storageService.saveToken(token);
  }

  @override
  Future<String?> getToken() async {
    try {
      return await StorageService.getToken();
    } catch (e) {
      print("Error getting token from storage: $e");
      return null;
    }
  }

  @override
  Future<model.User?> updateProfile({
    required String namaLengkap,
    required String email,
    String? fotoProfile,
  }) async {
    try {
      final userId = await _getCurrentUserId();
      final token = await StorageService.getToken();
      if (userId == null || token == null) {
        return null;
      }

      final response = await _apiService.updateUserProfile(
        userId: userId,
        token: token,
        userData: {
          'nama_lengkap': namaLengkap,
          'email': email,
          if (fotoProfile != null) 'foto_profile': fotoProfile,
        },
      );
      if (response['success']) {
        final user = model.User.fromJson(response['data']);
        await _saveUserSession(user);
        return user;
      }
      return null;
    } catch (e) {
      print("Error during profile update: $e");
      return null;
    }
  }

  @override
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final userId = await _getCurrentUserId();
      final token = await StorageService.getToken();
      if (userId == null || token == null) {
        return false;
      }

      final response = await _apiService.changePassword(
        userId: userId,
        token: token,
        currentPassword: oldPassword,
        newPassword: newPassword,
      );
      return response['success'] ?? false;
    } catch (e) {
      print("Error during password change: $e");
      return false;
    }
  }

  /// Helper method to get current user ID
  Future<String?> _getCurrentUserId() async {
    final user = await getCurrentUser();
    return user?.idUsers.toString();
  }
}
