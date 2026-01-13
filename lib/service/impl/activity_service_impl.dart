import 'package:smartwaste/service/activity_service.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/core/storage/storage_service.dart';
import 'package:smartwaste/models/user_activity_model.dart';

class ActivityServiceImpl implements ActivityService {
  final ApiService _apiService;

  ActivityServiceImpl({required ApiService apiService})
      : _apiService = apiService;

  @override
  Future<List<UserActivityWithDetails>> getUserActivities(String userId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return [];
      final response =
          await _apiService.getUserActivities(userId: userId, token: token);
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data
            .map((json) => UserActivityWithDetails.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      print("Error fetching user activities: $e");
      return [];
    }
  }

  @override
  Future<bool> logActivity(
      {required String userId, required int wasteId}) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return false;
      final response = await _apiService.logActivity(
        userId: userId,
        token: token,
        wasteId: wasteId,
      );
      return response['success'] ?? false;
    } catch (e) {
      print("Error logging activity: $e");
      return false;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return [];
      final userId = await StorageService.getUserId();
      final response = await _apiService.getLeaderboard(userId: userId ?? '', token: token);
      if (response['success']) {
        List<dynamic> data = response['data'];
        return List<Map<String, dynamic>>.from(data);
      }
      return [];
    } catch (e) {
      print("Error fetching leaderboard: $e");
      return [];
    }
  }
}
