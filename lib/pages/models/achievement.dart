// lib/pages/achivement/achievement_points.dart

class Achievement {
  final String title;
  final String description;
  final int points;

  Achievement({
    required this.title,
    required this.description,
    required this.points,
  });
}

class AchievementService {
  // Contoh data prestasi
  final List<Achievement> _achievements = [
    Achievement(
      title: "Login Harian",
      description: "Mendapatkan point 10 karena login hari ini.",
      points: 10,
    ),
    Achievement(
      title: "Deteksi Sampah",
      description: "Mendeteksi sampah menggunakan kamera.",
      points: 20,
    ),
    Achievement(
      title: "Buang Sampah Benar",
      description: "Menempatkan sampah ke tempat yang sesuai (AR).",
      points: 50,
    ),
    Achievement(
      title: "Pemain Peduli Lingkungan",
      description: "Menyelesaikan 5 deteksi sampah dalam sehari.",
      points: 30,
    ),
  ];

  // Mendapatkan semua prestasi
  List<Achievement> getAllAchievements() {
    return _achievements;
  }

  // Mendapatkan total point
  int getTotalPoints() {
    int total = 0;
    for (var ach in _achievements) {
      total += ach.points;
    }
    return total;
  }
}
