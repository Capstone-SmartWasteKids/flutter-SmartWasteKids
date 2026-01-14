// lib/models/leaderboard_models.dart
import 'user_models.dart';

class Level {
  final int id;
  final String name;
  final int minPoints;
  final String? badgeUrl;

  Level({
    required this.id,
    required this.name,
    required this.minPoints,
    this.badgeUrl,
  });

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      minPoints: int.tryParse(json['min_points'].toString()) ?? 0,
      badgeUrl: json['badge_url'],
    );
  }
}

class LeaderboardEntry {
  final User user;
  final int rank;
  final int totalPoints;

  LeaderboardEntry({
    required this.user,
    required this.rank,
    required this.totalPoints,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      user: User.fromJson(json['user']),
      rank: int.tryParse(json['rank'].toString()) ?? 0,
      totalPoints: int.tryParse(json['total_points'].toString()) ?? 0,
    );
  }
}
