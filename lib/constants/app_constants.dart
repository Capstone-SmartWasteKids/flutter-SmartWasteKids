import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color secondaryGreen = Color(0xFF2E7D32);
  static const Color accentYellow = Color(0xFFFFD600);
  static const Color accentAmber = Color(0xFFFFB300);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color lightGrey = Color(0xFFE0E0E0);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFFF8F00);
}

class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.primaryGreen,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.primaryGreen,
  );

  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    color: AppColors.primaryGreen,
  );

  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    color: AppColors.primaryGreen,
  );

  static const TextStyle button = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
  );
}

class AppStrings {
  static const String appName = 'SmartWasteKids';
  static const String login = 'Login';
  static const String register = 'Register';
  static const String username = 'Username';
  static const String password = 'Password';
  static const String email = 'Email';
  static const String fullName = 'Nama Lengkap';
  static const String forgotPassword = 'Lupa Password?';
  static const String loginWithGoogle = 'Masuk dengan Google';
  static const String dontHaveAccount = 'Belum punya akun?';
  static const String alreadyHaveAccount = 'Sudah punya akun?';
  static const String or = 'ATAU';
  static const String welcome = 'Selamat Datang';
  static const String loginSuccess = 'Berhasil!';
  static const String registerSuccess = 'Registrasi Berhasil!';
  static const String error = 'Error';
  static const String warning = 'Peringatan';
  static const String success = 'Berhasil';
  static const String ok = 'OK';
  static const String cancel = 'Batal';
  static const String tryAgain = 'Coba Lagi';
  static const String back = 'Kembali';
  static const String next = 'Lanjut';
  static const String save = 'Simpan';
  static const String edit = 'Edit';
  static const String delete = 'Hapus';
  static const String search = 'Cari';
  static const String home = 'Beranda';
  static const String detect = 'Deteksi';
  static const String achievement = 'Pencapaian';
  static const String profile = 'Profil';
  static const String points = 'Poin';
  static const String level = 'Level';
  static const String activities = 'Aktivitas';
  static const String settings = 'Pengaturan';
  static const String logout = 'Keluar';
  static const String camera = 'Kamera';
  static const String gallery = 'Galeri';
  static const String scan = 'Pindai';
  static const String result = 'Hasil';
  static const String description = 'Deskripsi';
  static const String funFact = 'Fakta Menarik';
  static const String decompositionTime = 'Waktu Penguraian';
  static const String category = 'Kategori';
  static const String bin = 'Tempat Sampah';
  static const String correct = 'Benar';
  static const String incorrect = 'Salah';
  static const String congratulations = 'Selamat!';
  static const String youEarned = 'Kamu mendapatkan';
  static const String pointsEarned = 'poin';
  static const String newAchievement = 'Pencapaian Baru!';
  static const String unlock = 'Buka';
  static const String locked = 'Terkunci';
  static const String progress = 'Progres';
  static const String target = 'Target';
  static const String reward = 'Hadiah';
  static const String badge = 'Lencana';
  static const String title = 'Judul';
  static const String message = 'Pesan';
  static const String send = 'Kirim';
  static const String code = 'Kode';
  static const String verification = 'Verifikasi';
  static const String verify = 'Verifikasi';
  static const String resend = 'Kirim Ulang';
  static const String changePassword = 'Ubah Password';
  static const String currentPassword = 'Password Saat Ini';
  static const String newPassword = 'Password Baru';
  static const String confirmPassword = 'Konfirmasi Password';
  static const String passwordNotMatch = 'Password tidak cocok';
  static const String passwordRequired = 'Password harus diisi';
  static const String emailRequired = 'Email harus diisi';
  static const String usernameRequired = 'Username harus diisi';
  static const String fullNameRequired = 'Nama lengkap harus diisi';
  static const String invalidEmail = 'Email tidak valid';
  static const String weakPassword = 'Password terlalu lemah';
  static const String loginFailed = 'Login gagal';
  static const String registerFailed = 'Registrasi gagal';
  static const String networkError = 'Koneksi error';
  static const String serverError = 'Server error';
  static const String unknownError = 'Terjadi kesalahan yang tidak diketahui';
  static const String noData = 'Tidak ada data';
  static const String loading = 'Memuat...';
  static const String pleaseWait = 'Mohon tunggu...';
  static const String somethingWentWrong = 'Terjadi kesalahan';
  static const String retry = 'Coba Lagi';
  static const String noInternet = 'Tidak ada koneksi internet';
  static const String checkConnection = 'Periksa koneksi internet Anda';
  static const String cameraPermission = 'Izin Kamera';
  static const String cameraPermissionDenied = 'Izin kamera ditolak';
  static const String cameraPermissionRequired =
      'Izin kamera diperlukan untuk menggunakan fitur ini';
  static const String openSettings = 'Buka Pengaturan';
  static const String cancelPermission = 'Batal';
  static const String grantPermission = 'Berikan Izin';
  static const String enableCamera = 'Aktifkan Kamera';
  static const String enableCameraMessage =
      'Anda perlu mengaktifkan kamera untuk menggunakan fitur ini';
  static const String enable = 'Aktifkan';
  static const String disable = 'Nonaktifkan';
  static const String enableLocation = 'Aktifkan Lokasi';
  static const String enableLocationMessage =
      'Anda perlu mengaktifkan lokasi untuk menggunakan fitur ini';
  static const String locationPermission = 'Izin Lokasi';
  static const String locationPermissionDenied = 'Izin lokasi ditolak';
  static const String locationPermissionRequired =
      'Izin lokasi diperlukan untuk menggunakan fitur ini';
  static const String noLocationPermission = 'Tidak ada izin lokasi';
  static const String noLocationPermissionMessage =
      'Anda perlu memberikan izin lokasi untuk menggunakan fitur ini';
  static const String noLocationService = 'Layanan lokasi tidak tersedia';
  static const String noLocationServiceMessage =
      'Layanan lokasi tidak tersedia di perangkat ini';
  static const String noLocationData = 'Tidak ada data lokasi';
  static const String noLocationDataMessage =
      'Tidak dapat mendapatkan data lokasi';
  static const String locationTimeout = 'Timeout lokasi';
  static const String locationTimeoutMessage =
      'Tidak dapat mendapatkan lokasi dalam waktu yang ditentukan';
  static const String locationError = 'Error lokasi';
  static const String locationErrorMessage =
      'Terjadi kesalahan saat mendapatkan lokasi';
}
