// lib/service/achievement_service.dart

import 'package:smartwaste/core/network/api_service.dart';

/// Service untuk menangani data pencapaian (achievement).
class AchievementService {
  final ApiService _apiService;

  AchievementService(this._apiService);

  /// Mengambil daftar semua pencapaian yang tersedia.
  Future<Map<String, dynamic>> getAchievements() async {
    return _apiService.getAchievements();
  }

  /// Mengambil daftar pencapaian yang telah diraih pengguna.
  Future<Map<String, dynamic>> getUserAchievements({required String token}) async {
    return _apiService.getUserAchievements(token: token);
  }

  /// Membuka (unlock) pencapaian tertentu untuk pengguna.
  Future<Map<String, dynamic>> unlockAchievement({
    required String token,
    required int achievementId,
  }) async {
    return _apiService.unlockAchievement(token: token, achievementId: achievementId);
  }
}