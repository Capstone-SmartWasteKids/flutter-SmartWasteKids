/// lib/constants/api_constants.dart
/// SmartWaste Kids API Constants
/// Backend: Flask (port 5001)

class ApiConstants {
  /// =======================
  /// BASE URL
  /// =======================
  // Emulator Android → 10.0.2.2
  // Device fisik → IP LAN / domain
  static const String baseUrl = 'http://10.137.104.174:5001';

  /// =======================
  /// AUTH
  /// =======================
  static const String login = '$baseUrl/api/auth/login';
  static const String register = '$baseUrl/api/auth/register';
  static const String loginWithGoogle = '$baseUrl/api/auth/google';
  static const String forgotPassword = '$baseUrl/api/auth/forgot-password';
  static const String resetPassword = '$baseUrl/api/auth/reset-password';

  /// =======================
  /// USER
  /// =======================
  static const String getUserProfile = '$baseUrl/api/users/profile';
  static const String updateUserProfile = '$baseUrl/api/users/profile';

  static const String getUserActivities = '$baseUrl/api/users/activities';

  // Change password (tidak perlu userId karena JWT menentukan user)
  static const String changePassword = '$baseUrl/api/users/password';

  /// =======================
  /// WASTE
  /// =======================
  static const String getWasteCategories = '$baseUrl/api/waste-categories';
  static const String getWasteItems = '$baseUrl/api/waste-items';
  static const String getWasteByLabel = '$baseUrl/api/waste-items/label';
  static const String logActivity = '$baseUrl/api/user-activities';

  /// =======================
  /// ACHIEVEMENTS
  /// =======================
  static const String getAchievements = '$baseUrl/api/achievements';
  static const String getUserAchievements = '$baseUrl/api/user-achievements';
  static const String unlockAchievement =
      '$baseUrl/api/user-achievements/unlock';

  /// =======================
  /// BIN
  /// =======================
  static const String getBins = '$baseUrl/api/bins';

  /// =======================
  /// EDUCATION
  /// =======================
  static const String getEducationContents = '$baseUrl/api/waste-education';

  static String getEducationContentById(String id) =>
      '$baseUrl/api/waste-education/$id';

  // Opsional, backend belum ada filter by category
  static String getEducationByCategory(String category) =>
      '$baseUrl/api/waste-education?category=$category';

  /// =======================
  /// HISTORY
  /// =======================
  static const String getHistoryWaste = '$baseUrl/api/history/waste';

  /// =======================
  /// LEVEL
  /// =======================
  static const String getLevels = '$baseUrl/api/levels';

  // GET user level berdasarkan JWT
  static const String getUserLevel = '$baseUrl/api/users/level';

  /// =======================
  /// ACTIVITY & LEADERBOARD
  /// =======================
  static const String activity = '$baseUrl/api/activities';
  static const String leaderboard = '$baseUrl/api/leaderboard';

  /// =======================
  /// AI PREDICTION
  /// =======================
  static const String predictWaste = '$baseUrl/api/waste/predict';

  /// =======================
  /// GOOGLE ACCOUNT (OPTIONAL)
  /// =======================
  // NOTE: backend belum tersedia
  static String linkGoogle(String userId) =>
      '$baseUrl/api/auth/user/$userId/google/link';

  static String unlinkGoogle(String userId) =>
      '$baseUrl/api/auth/user/$userId/google/unlink';

  /// =======================
  /// UPLOAD PROFILE PHOTO (OPTIONAL)
  /// =======================
  // NOTE: backend belum tersedia
  static const String uploadProfilePhoto =
      '$baseUrl/api/users/upload-profile-photo';
}
