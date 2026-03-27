import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/models/achievement_model.dart';
import 'package:smartwaste/models/user_activity_model.dart';

class AchievementService {
  final ApiService _apiService = ApiService();
  
  // Get all achievements
  Future<List<Achievement>> getAchievements() async {
    try {
      final response = await _apiService.getAchievements();
      
      if (response['success']) {
        final List<dynamic> achievementsData = response['data'];
        return achievementsData.map((data) => Achievement.fromJson(data)).toList();
      } else {
        throw Exception('Failed to load achievements: ${response['message']}');
      }
    } catch (e) {
      throw Exception('Error loading achievements: $e');
    }
  }
  
  // Get user achievements
  Future<List<Achievement>> getUserAchievements({
    required String userId,
    required String token,
  }) async {
    try {
      final response = await _apiService.getUserAchievements(
        userId: userId,
        token: token,
      );
      
      if (response['success']) {
        final List<dynamic> achievementsData = response['data'];
        return achievementsData.map((data) => Achievement.fromJson(data)).toList();
      } else {
        throw Exception('Failed to load user achievements: ${response['message']}');
      }
    } catch (e) {
      throw Exception('Error loading user achievements: $e');
    }
  }
  
  // Check and unlock achievements based on user activities
  Future<List<Achievement>> checkAndUnlockAchievements({
    required String userId,
    required String token,
    required List<UserActivity> userActivities,
  }) async {
    try {
      // Get all achievements
      final allAchievements = await getAchievements();
      
      // Get user's current achievements
      final userAchievements = await getUserAchievements(
        userId: userId,
        token: token,
      );
      
      // Create a set of unlocked achievement IDs for faster lookup
      final unlockedAchievementIds = userAchievements
          .where((achievement) => achievement.isUnlocked)
          .map((achievement) => achievement.achievementId)
          .toSet();
      
      // Calculate progress for each achievement
      final achievementsWithProgress = <Achievement>[];
      final newlyUnlockedAchievements = <Achievement>[];
      
      for (final achievement in allAchievements) {
        // Calculate current progress based on user activities
        int currentProgress = 0;
        
        // Different achievement types might have different progress calculations
        // This is a simplified example where we count total activities
        if (achievement.title.contains('Deteksi')) {
          currentProgress = userActivities.length;
        }
        
        // Create a new achievement object with updated progress
        final achievementWithProgress = Achievement(
          achievementId: achievement.achievementId,
          title: achievement.title,
          description: achievement.description,
          targetCount: achievement.targetCount,
          rewardPoints: achievement.rewardPoints,
          badgeAsset: achievement.badgeAsset,
          isUnlocked: unlockedAchievementIds.contains(achievement.achievementId) ||
                     currentProgress >= achievement.targetCount,
          currentProgress: currentProgress,
        );
        
        achievementsWithProgress.add(achievementWithProgress);
        
        // Check if this is a newly unlocked achievement
        if (achievementWithProgress.isUnlocked && 
            !unlockedAchievementIds.contains(achievement.achievementId)) {
          newlyUnlockedAchievements.add(achievementWithProgress);
          
          // Unlock the achievement on the server
          await _apiService.unlockAchievement(
            userId: userId,
            token: token,
            achievementId: achievement.achievementId,
          );
        }
      }
      
      return achievementsWithProgress;
    } catch (e) {
      throw Exception('Error checking achievements: $e');
    }
  }
}