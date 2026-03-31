import 'package:flutter/material.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/achievement_model.dart';

/// Widget kartu untuk menampilkan satu pencapaian (achievement).
///
/// Widget ini dirancang untuk digunakan di dalam grid dan menampilkan
/// status pencapaian (terkunci atau terbuka) beserta detailnya.
class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: isUnlocked
            ? AppColors.white.withValues(alpha: 0.95)
            : AppColors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isUnlocked ? 0.1 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Badge/Ikon Pencapaian
          Expanded(
            flex: 3,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: isUnlocked
                    ? AppColors.accentYellow.withValues(alpha: 0.2)
                    : AppColors.grey.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: isUnlocked
                  ? achievement.badgeAssets != null
                      ? ClipOval(
                          child: Image.network(
                            achievement.badgeAssets!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.emoji_events,
                                color: AppColors.accentYellow,
                                size: 40,
                              );
                            },
                          ),
                        )
                      : Icon(
                          Icons.emoji_events,
                          color: AppColors.accentYellow,
                          size: 40,
                        )
                  : Icon(
                      Icons.lock,
                      color: AppColors.grey,
                      size: 40,
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // Judul dan Deskripsi
          Expanded(
            flex: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  achievement.judulPenghargaan,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body2.copyWith(
                    color: isUnlocked ? Colors.black87 : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "+${achievement.poinPenghargaan} Poin",
                  style: AppTextStyles.body2.copyWith(
                    color: isUnlocked ? AppColors.primaryGreen : Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
