class ApiConstants {
  static const String baseUrl = 'http://10.137.99.208:5001';
  static const String api = '$baseUrl/api/auth';

  // Auth Endpoints
  static const String login = '$baseUrl/api/auth/login';
  static const String register = '$baseUrl/api/auth/register';
  static const String loginWithGoogle = '$baseUrl/api/auth/google';
  static const String forgotPassword = '$baseUrl/api/auth/forgot-password';
  static const String resetPassword = '$baseUrl/api/auth/reset-password';

  // User Endpoints
  static const String getUserProfile = '$baseUrl/api/users/profile';
  static const String updateUserProfile = '$baseUrl/api/users/profile';
  static const String getUserActivities = '$baseUrl/api/users/activities';

  // Waste Endpoints
  static const String getWasteCategories = '$baseUrl/api/waste-categories';
  static const String getWasteItems = '$baseUrl/api/waste-items';
  static const String getWasteByLabel = '$baseUrl/api/waste-items/label';
  static const String logActivity = '$baseUrl/api/user-activities';

  // Achievement Endpoints
  static const String getAchievements = '$baseUrl/api/achievements';
  static const String getUserAchievements = '$baseUrl/api/user-achievements';
  static const String unlockAchievement =
      '$baseUrl/api/user-achievements/unlock';

  // Bin Endpoints
  static const String getBins = '$baseUrl/api/bins';

  // =======================================================
  // === ENDPOINT PREDIKSI MODEL DATASET ===
  // =======================================================
  static const String predictWaste = '$baseUrl/api/waste/predict';

  // =========================
  // WASTE & GAME
  // =========================
  static const String wasteCategories = '$api/waste/categories';
  static const String wasteItems = '$api/waste/items';
  static const String activity = '$api/activity';
  static const String leaderboard = '$api/leaderboard';

  // =========================
  // EDUCATION ENDPOINTS
  // =========================
  static const String wasteEducation = '$baseUrl/api/waste-education';
  static const String getEducationContents = '$baseUrl/api/waste-education';
  static String getEducationContentById(String id) =>
      '$baseUrl/api/waste-education/$id';
  static String getEducationByCategory(String category) =>
      '$baseUrl/api/waste-education/category/$category';

  // =======================================================
  // === USER PROFILE MANAGEMENT ENDPOINTS (BARU) ===
  // =======================================================

  // Endpoint untuk mengunggah foto profil
  static const String uploadProfilePhoto = '$baseUrl/api/users/profile/photo';

  // Helper method untuk endpoint spesifik user yang lebih konsisten
  // Basis URL untuk operasi user adalah /api/users
  static String _userApi = '$baseUrl/api/users';

  // Endpoint untuk mengubah password user tertentu
  static String userPassword(String userId) => '$_userApi/$userId/password';

  // Endpoint untuk menghubungkan akun Google
  static String linkGoogle(String userId) => '$_userApi/$userId/link-google';

  // Endpoint untuk memutuskan koneksi akun Google
  static String unlinkGoogle(String userId) =>
      '$_userApi/$userId/unlink-google';

  // --- PERBAIKAN HELPER METHOD YANG ADA ---
  // Helper method di bawah ini telah diperbaiki untuk menggunakan basis URL yang benar

  // Endpoint untuk data user tertentu
  static String user(String userId) => '$_userApi/$userId';

  // Endpoint untuk memperbarui profil user tertentu
  static String updateProfile(String userId) => '$_userApi/$userId/profile';

  // =======================================================
  // === ENDPOINT TAMBAHAN UNTUK FITUR BARU ===
  // =======================================================

  // History Endpoints
  static const String getHistoryWaste = '$baseUrl/api/history/waste';

  // Level Endpoints
  static const String getLevels = '$baseUrl/api/levels';
  static String getUserLevel(String userId) =>
      '$baseUrl/api/users/level/$userId';
}
