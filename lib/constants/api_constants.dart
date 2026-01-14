/// lib/constants/api_constants.dart
/// SmartWaste Kids API Constants
/// Backend: Flask (port 5001)

class ApiConstants {
  /// =======================
  /// BASE URL
  /// =======================

  // Emulator Android → 10.0.2.2
  // Device fisik → IP LAN / domain
  static const String baseUrl = 'http://10.137.62.109:5001';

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

  /// user password
  static String userPassword(String userId) =>
      '$baseUrl/api/auth/user/$userId/password';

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

  /// (opsional, jika nanti backend ada filter kategori)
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

  static String getUserLevel(String userId) =>
      '$baseUrl/api/users/level/$userId';

  /// =======================
  /// ACTIVITY & LEADERBOARD
  /// =======================

  static const String activity = '$baseUrl/api/auth/activity';

  static const String leaderboard = '$baseUrl/api/auth/leaderboard';

  /// =======================
  /// AI PREDICTION
  /// =======================

  static const String predictWaste = '$baseUrl/api/waste/predict';

  /// =======================
  /// GOOGLE ACCOUNT (OPTIONAL)
  /// =======================

  static String linkGoogle(String userId) =>
      '$baseUrl/api/auth/user/$userId/google/link';

  static String unlinkGoogle(String userId) =>
      '$baseUrl/api/auth/user/$userId/google/unlink';

  /// =======================
  /// UPLOAD (FUTURE)
  /// =======================

  static const String uploadProfilePhoto =
      '$baseUrl/api/users/upload-profile-photo';
}
