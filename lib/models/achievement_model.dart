class Achievement {
  final int achievementId;
  final String title;
  final String? description;
  final int targetCount;
  final int rewardPoints;
  final String? badgeAsset;
  final bool isUnlocked;
  final int? currentProgress;

  Achievement({
    required this.achievementId,
    required this.title,
    this.description,
    required this.targetCount,
    required this.rewardPoints,
    this.badgeAsset,
    this.isUnlocked = false,
    this.currentProgress = 0,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      achievementId: json['achievement_id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      targetCount: json['target_count'] ?? 10,
      rewardPoints: json['reward_points'] ?? 100,
      badgeAsset: json['badge_asset'],
      isUnlocked: json['is_unlocked'] ?? false,
      currentProgress: json['current_progress'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'achievement_id': achievementId,
      'title': title,
      'description': description,
      'target_count': targetCount,
      'reward_points': rewardPoints,
      'badge_asset': badgeAsset,
      'is_unlocked': isUnlocked,
      'current_progress': currentProgress,
    };
  }
}