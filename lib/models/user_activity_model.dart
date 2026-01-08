class UserActivity {
  final int activityId;
  final int userId;
  final int? wasteId;
  final String? wasteName;
  final int? binId;
  final String? binType;
  final bool isCorrect;
  final int pointsEarned;
  final DateTime createdAt;

  UserActivity({
    required this.activityId,
    required this.userId,
    this.wasteId,
    this.wasteName,
    this.binId,
    this.binType,
    required this.isCorrect,
    required this.pointsEarned,
    required this.createdAt,
  });

  factory UserActivity.fromJson(Map<String, dynamic> json) {
    return UserActivity(
      activityId: json['activity_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      wasteId: json['waste_id'],
      wasteName: json['waste_name'],
      binId: json['bin_id'],
      binType: json['bin_type'],
      isCorrect: json['is_correct'] ?? false,
      pointsEarned: json['points_earned'] ?? 0,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activity_id': activityId,
      'user_id': userId,
      'waste_id': wasteId,
      'waste_name': wasteName,
      'bin_id': binId,
      'bin_type': binType,
      'is_correct': isCorrect,
      'points_earned': pointsEarned,
      'created_at': createdAt.toIso8601String(),
    };
  }
}