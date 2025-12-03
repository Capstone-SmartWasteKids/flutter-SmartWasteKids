class AchievementController {
  // Dummy points
  int dailyLoginPoints = 10;
  int detectPoints = 20;
  int arPoints = 50;

  int totalPoints = 120;

  void addDailyLoginPoints() {
    totalPoints += dailyLoginPoints;
  }

  void addDetectPoints() {
    totalPoints += detectPoints;
  }

  void addARPoints(int points) {
    totalPoints += points; // points between 20-50
  }
}
