class AchievementPoints {
  final String title;
  final int points;
  final String description;

  AchievementPoints({required this.title, required this.points, required this.description});
}

List<AchievementPoints> dummyAchievements = [
  AchievementPoints(title: "Login Harian", points: 10, description: "Mendapatkan 10 point karena login setiap hari."),
  AchievementPoints(title: "Deteksi Sampah", points: 20, description: "Mendapatkan 20 point karena mendeteksi sampah."),
  AchievementPoints(title: "AR Mode", points: 50, description: "Mendapatkan 50 point karena menaruh sampah di tempat yang benar."),
];
