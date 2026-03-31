// achievement_points.dart

class AchievementPoints {
  final String id; // Tambahkan ID untuk identifikasi unik
  final String title;
  final String description;
  final int points;
  final bool isUnlocked; // <-- TAMBAHKAN PROPERTI INI

  AchievementPoints({
    required this.id, // Tambahkan ke konstruktor
    required this.title,
    required this.description,
    required this.points,
    required this.isUnlocked, // <-- TAMBAHKAN KE KONSTRUKTOR
  });
}
