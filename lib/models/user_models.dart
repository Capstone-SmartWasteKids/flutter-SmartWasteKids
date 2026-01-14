// lib/models/user_models.dart

// Tambahkan import ini untuk menggunakan kelas WasteItem
import 'waste_models.dart';

class User {
  final String id;
  final String username;
  final String email;
  final String namaLengkap;
  final String? profileImageUrl;
  final int points;
  final int levelId;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.namaLengkap,
    this.profileImageUrl,
    this.points = 0,
    this.levelId = 1,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      namaLengkap: json['nama_lengkap'] ?? '',
      profileImageUrl: json['profile_image_url'],
      points: int.tryParse(json['points'].toString()) ?? 0,
      levelId: int.tryParse(json['level_id'].toString()) ?? 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  // Getter untuk nama tampilan yang lebih bersih
  String get displayName => namaLengkap.isNotEmpty ? namaLengkap : username;
}

class UserActivity {
  final String id;
  final User user;
  final WasteItem wasteItem; // Membutuhkan WasteItem
  final int pointsEarned;
  final DateTime createdAt;

  UserActivity({
    required this.id,
    required this.user,
    required this.wasteItem,
    required this.pointsEarned,
    required this.createdAt,
  });

  factory UserActivity.fromJson(Map<String, dynamic> json) {
    return UserActivity(
      id: json['id']?.toString() ?? '',
      user: User.fromJson(json['user']),
      wasteItem: WasteItem.fromJson(json['waste_item']),
      pointsEarned: int.tryParse(json['points_earned'].toString()) ?? 0,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}