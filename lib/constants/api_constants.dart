class ApiConstants {
  static const String baseUrl = 'http://192.168.56.47:5001';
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
  // Endpoint untuk mengirim gambar ke backend untuk diprediksi
  // oleh model Machine Learning (MobileNet).
  static const String predictWaste = '$baseUrl/api/waste/predict';

  // =========================
  // WASTE & GAME
  // =========================
  static const String wasteCategories = '$api/waste/categories';
  static const String wasteItems = '$api/waste/items';
  static const String activity = '$api/activity';
  static const String leaderboard = '$api/leaderboard';

  // =========================
  // USER
  // =========================
  static String user(String userId) => '$api/user/$userId';
  static String updateProfile(String userId) => '$api/user/$userId/profile';
  static String changePassword(String userId) => '$api/user/$userId/password';

  // =========================
  // EDUCATION ENDPOINTS
  // =========================
  // Endpoint untuk konten edukasi sampah
  static const String wasteEducation = '$baseUrl/api/waste-education';
  static const String getEducationContents = '$baseUrl/api/waste-education';
  static String getEducationContentById(String id) =>
      '$baseUrl/api/waste-education/$id';
  static String getEducationByCategory(String category) =>
      '$baseUrl/api/waste-education/category/$category';
}
