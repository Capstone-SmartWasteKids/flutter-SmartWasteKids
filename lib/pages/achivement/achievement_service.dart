import 'achievement_points.dart';

class AchievementService {
  // Mendapatkan semua achievement
  List<AchievementPoints> getAllAchievements() {
    return dummyAchievements;
  }

  // Mendapatkan total point
  int getTotalPoints() {
    int total = 0;
    for (var item in dummyAchievements) {
      total += item.points;
    }
    return total;
  }
}
