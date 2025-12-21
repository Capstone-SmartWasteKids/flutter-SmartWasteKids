// models/user_model.dart
class UserModel {
  final String id;
  final String name;
  final String email;
  final String level;
  final String joinDate;
  final int profileCompletion;
  final int totalPoints;
  final List<String> badges;
  final String avatar; // Tambahkan field avatar

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.level,
    required this.joinDate,
    required this.profileCompletion,
    required this.totalPoints,
    required this.badges,
    this.avatar = 'default', // Default avatar
  });

  // Method untuk membuat copy dari user dengan data yang diperbarui
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? level,
    String? joinDate,
    int? profileCompletion,
    int? totalPoints,
    List<String>? badges,
    String? avatar,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      level: level ?? this.level,
      joinDate: joinDate ?? this.joinDate,
      profileCompletion: profileCompletion ?? this.profileCompletion,
      totalPoints: totalPoints ?? this.totalPoints,
      badges: badges ?? this.badges,
      avatar: avatar ?? this.avatar,
    );
  }
}