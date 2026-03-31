import 'package:smartwaste/models/achievement_model.dart';
import 'package:smartwaste/models/user_achievement_model.dart';

abstract class AchievementService {
  /// Mengambil semua penghargaan yang tersedia.
  Future<List<Achievement>> getAchievements();

  /// Mengambil penghargaan yang telah diraih user.
  Future<List<UserAchievementWithDetails>> getUserAchievements(String userId);

  /// Membuka penghargaan baru untuk user.
  Future<bool> unlockAchievement({required String userId, required int achievementId});
}