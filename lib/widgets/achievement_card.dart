import 'package:flutter/material.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/achievement_model.dart';

class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback? onTap;
  final bool showProgress;
  final double? customProgress; // Opsional, jika ingin mengirim progress dari luar

  const AchievementCard({
    super.key,
    required this.achievement,
    this.onTap,
    this.showProgress = true,
    this.customProgress,
  });

  // Helper untuk mendapatkan persentase progress
  double get _progressPercentage {
    if (customProgress != null) return customProgress!;
    if (achievement.targetCount <= 0) return 0.0;
    return (achievement.currentProgress ?? 0) / achievement.targetCount;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: achievement.isUnlocked 
                  ? AppColors.white.withValues(alpha: 0.9)
                  : AppColors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                // Badge Icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: achievement.isUnlocked 
                        ? AppColors.accentYellow.withValues(alpha: 0.3)
                        : AppColors.grey.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: achievement.isUnlocked
                      ? achievement.badgeAsset != null
                          ? Image.asset(
                              achievement.badgeAsset!,
                              width: 40,
                              height: 40,
                            )
                          : Icon(
                              Icons.emoji_events,
                              color: AppColors.accentYellow,
                              size: 30,
                            )
                      : Icon(
                          Icons.lock,
                          color: AppColors.grey,
                          size: 30,
                        ),
                ),
                
                const SizedBox(width: 15),
                
                // Achievement Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        achievement.title,
                        style: AppTextStyles.body1.copyWith(
                          color: achievement.isUnlocked 
                              ? AppColors.primaryGreen
                              : AppColors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (achievement.description != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          achievement.description!,
                          style: AppTextStyles.body2.copyWith(
                            color: achievement.isUnlocked 
                                ? AppColors.primaryGreen.withValues(alpha: 0.8)
                                : AppColors.grey.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                      if (showProgress && !achievement.isUnlocked) ...[
                        const SizedBox(height: 10),
                        // Progress Bar
                        Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.grey.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _progressPercentage.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.accentYellow,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Progress: ${achievement.currentProgress ?? 0}/${achievement.targetCount}",
                              style: AppTextStyles.body2.copyWith(
                                color: AppColors.grey,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              "${achievement.rewardPoints} poin",
                              style: AppTextStyles.body2.copyWith(
                                color: AppColors.accentYellow,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ] else if (achievement.isUnlocked) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppColors.success,
                              size: 16,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              "Tercapai",
                              style: AppTextStyles.body2.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              "+${achievement.rewardPoints} poin",
                              style: AppTextStyles.body2.copyWith(
                                color: AppColors.accentYellow,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}