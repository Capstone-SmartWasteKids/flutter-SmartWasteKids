// achievement_service.dart

import 'achievement_points.dart';

class AchievementService {
  // Method untuk mendapatkan semua achievement
  List<AchievementPoints> getAllAchievements() {
    return [
      // Achievement yang sudah dibuka
      AchievementPoints(
        id: '1',
        title: 'Pemula Detektor',
        description: 'Berhasil mendeteksi sampah pertama kali.',
        points: 10,
        isUnlocked: true, // <-- DIBUKA
      ),
      AchievementPoints(
        id: '2',
        title: 'Pecinta Plastik',
        description: 'Mendeteksi 5 jenis sampah plastik.',
        points: 25,
        isUnlocked: true, // <-- DIBUKA
      ),
      AchievementPoints(
        id: '3',
        title: 'Pahlawan Kertas',
        description: 'Mendeteksi 10 jenis sampah kertas.',
        points: 50,
        isUnlocked: true, // <-- DIBUKA
      ),

      // Achievement yang masih terkunci
      AchievementPoints(
        id: '4',
        title: 'Raja Daur Ulang',
        description: 'Mendeteksi 50 sampah dengan benar.',
        points: 100,
        isUnlocked: false, // <-- TERKUNCI
      ),
      AchievementPoints(
        id: '5',
        title: 'Master Organik',
        description: 'Ahli dalam mendeteksi sampah organik.',
        points: 75,
        isUnlocked: false, // <-- TERKUNCI
      ),
      AchievementPoints(
        id: '6',
        title: 'Guru Lingkungan',
        description: 'Selesaikan semua modul edukasi.',
        points: 150,
        isUnlocked: false, // <-- TERKUNCI
      ),
      // ... tambahkan achievement lainnya
    ];
  }

  // Method untuk mendapatkan total poin dari achievement yang sudah dibuka
  int getTotalPoints() {
    final achievements = getAllAchievements();
    int total = 0;
    for (var achievement in achievements) {
      if (achievement.isUnlocked) {
        total += achievement.points;
      }
    }
    return total;
  }

  // Method untuk membuka achievement (contoh logika)
  void unlockAchievement(String id) {
    // Di aplikasi nyata, Anda akan menyimpan status ini ke database atau SharedPreferences
    // Untuk contoh ini, kita hanya mencetak ke konsol
    print('Achievement with id $id has been unlocked!');
  }
}
