import 'package:smartwaste/service/achievement_service.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/core/storage/storage_service.dart';
import 'package:smartwaste/models/achievement_model.dart';
import 'package:smartwaste/models/user_achievement_model.dart';

class AchievementServiceImpl implements AchievementService {
  final ApiService _apiService;

  AchievementServiceImpl({required ApiService apiService})
      : _apiService = apiService;

  @override
  Future<List<Achievement>> getAchievements() async {
    try {
      final response = await _apiService.getAchievements();
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((json) => Achievement.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching achievements: $e");
      return [];
    }
  }

  @override
  Future<List<UserAchievementWithDetails>> getUserAchievements(
      String userId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return [];
      final response =
          await _apiService.getUserAchievements(userId: userId, token: token);
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data
            .map((json) => UserAchievementWithDetails.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      print("Error fetching user achievements: $e");
      return [];
    }
  }

  @override
  Future<bool> unlockAchievement(
      {required String userId, required int achievementId}) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return false;
      final response = await _apiService.unlockAchievement(
        userId: userId,
        token: token,
        achievementId: achievementId,
      );
      return response['success'] ?? false;
    } catch (e) {
      print("Error unlocking achievement: $e");
      return false;
    }
  }
}
