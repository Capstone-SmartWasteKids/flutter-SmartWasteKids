import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages local storage of user data, authentication tokens, and app state
/// using SharedPreferences. This service acts as a local cache for user
/// information to reduce API calls and provide offline data access.
class StorageService {
  // Keys for storing data in SharedPreferences
  static const String _userKey = 'user_data';
  static const String _tokenKey = 'auth_token';
  static const String _onboardingKey = 'onboarding_completed';

  /// Saves comprehensive user data to local storage after a successful login or registration.
  /// This data is retrieved from the backend's authentication endpoints.
  ///
  /// [userId] The unique ID of the user (from 'id_users' in the database).
  /// [userName] The user's username.
  /// [namaLengkap] The user's full name.
  /// [userEmail] The user's email address.
  /// [role] The user's role (e.g., 'admin', 'users').
  /// [currentLevel] The user's current level in the gamification system.
  /// [fotoProfile] The URL or path to the user's profile picture (can be null).
  static Future<void> saveUserData({
    required String userId,
    required String userName,
    required String namaLengkap,
    required String userEmail,
    required String role,
    required int currentLevel,
    String? fotoProfile,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final userData = {
      'userId': userId,
      'userName': userName,
      'namaLengkap': namaLengkap,
      'userEmail': userEmail,
      'role': role,
      'currentLevel': currentLevel,
      'fotoProfile': fotoProfile,
    };
    await prefs.setString(_userKey, jsonEncode(userData));
  }

  /// Retrieves all stored user data as a map.
  /// Returns null if no user data is found.
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString(_userKey);

    if (userDataString != null) {
      return jsonDecode(userDataString) as Map<String, dynamic>;
    }

    return null;
  }

  // --- Convenience Getters for Specific User Fields ---
  // These methods avoid decoding the entire JSON map when only one field is needed.

  /// Retrieves the stored user ID.
  static Future<String?> getUserId() async {
    final userData = await getUserData();
    return userData?['userId']?.toString();
  }

  /// Retrieves the stored user role.
  static Future<String?> getUserRole() async {
    final userData = await getUserData();
    return userData?['role']?.toString();
  }

  /// Retrieves the stored user level.
  static Future<int?> getUserLevel() async {
    final userData = await getUserData();
    return userData?['currentLevel'] as int?;
  }

  /// Retrieves the stored full name.
  static Future<String?> getNamaLengkap() async {
    final userData = await getUserData();
    return userData?['namaLengkap']?.toString();
  }

  /// Retrieves the stored profile picture URL/path.
  static Future<String?> getFotoProfile() async {
    final userData = await getUserData();
    return userData?['fotoProfile']?.toString();
  }

  // --- Authentication Token Management ---

  /// Saves the authentication token received from the backend.
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Retrieves the stored authentication token.
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Checks if a user is logged in by verifying the existence of a token.
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // --- App State Management ---

  /// Saves the onboarding completion status.
  static Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, completed);
  }

  /// Retrieves the onboarding completion status.
  /// Returns false by default if the status is not set.
  static Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  // --- Data Clearing ---

  /// Clears all stored data, including user data, auth token, and app state.
  /// This should typically be called on logout.
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /// Clears only the user data and auth token, keeping other app states like onboarding.
  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_tokenKey);
  }
}
