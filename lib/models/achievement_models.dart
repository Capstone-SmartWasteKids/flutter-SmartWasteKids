// lib/models/achievement_models.dart

// Tambahkan import ini untuk menggunakan kelas User
import 'user_models.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final String? iconUrl;
  final int pointsRequired;
  final String type; // e.g., 'log_waste', 'reach_level'

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    this.iconUrl,
    required this.pointsRequired,
    required this.type,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      iconUrl: json['icon_url'],
      pointsRequired: int.tryParse(json['points_required'].toString()) ?? 0,
      type: json['type'] ?? '',
    );
  }
}

class UserAchievement {
  final String id;
  final User user; // Membutuhkan User
  final Achievement achievement;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  UserAchievement({
    required this.id,
    required this.user,
    required this.achievement,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  factory UserAchievement.fromJson(Map<String, dynamic> json) {
    return UserAchievement(
      id: json['id']?.toString() ?? '',
      user: User.fromJson(json['user']),
      achievement: Achievement.fromJson(json['achievement']),
      isUnlocked: json['is_unlocked'] ?? false,
      unlockedAt: json['unlocked_at'] != null
          ? DateTime.tryParse(json['unlocked_at'])
          : null,
    );
  }
}