// lib/pages/achievement/achievement_detail_page.dart

import 'package:flutter/material.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/theme/app_theme.dart';

class AchievementDetailPage extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;

  const AchievementDetailPage({
    Key? key,
    required this.achievement,
    required this.isUnlocked,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pencapaian'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            // Ikon Pencapaian
            CircleAvatar(
              radius: 60,
              backgroundColor: isUnlocked ? AppColors.primary.withOpacity(0.2) : Colors.grey.shade300,
              child: Icon(
                Icons.emoji_events,
                color: isUnlocked ? AppColors.secondary : Colors.grey.shade600,
                size: 60,
              ),
              // TODO: Ganti dengan Image.network(achievement.iconUrl) jika ada URL
            ),
            const SizedBox(height: 24),
            
            // Judul dan Status
            Text(
              achievement.title,
              style: AppTextStyles.headline1.copyWith(fontSize: 26),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isUnlocked ? Icons.check_circle : Icons.lock,
                  color: isUnlocked ? AppColors.primary : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  isUnlocked ? 'Terbuka' : 'Terkunci',
                  style: AppTextStyles.bodyText1.copyWith(
                    color: isUnlocked ? AppColors.primary : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            
            // Deskripsi
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Deskripsi',
                style: AppTextStyles.headline6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              achievement.description,
              style: AppTextStyles.bodyText1,
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 24),
            
            // Detail Lainnya
            _buildDetailCard('Poin yang Diperoleh', '${achievement.pointsRequired} Poin'),
            const SizedBox(height: 12),
            _buildDetailCard('Tipe', _formatType(achievement.type)),
            
            // Placeholder untuk Progress (jika ada data progress dari backend)
            if (!isUnlocked) ...[
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Progres',
                  style: AppTextStyles.headline6,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: 0.4, // Ganti dengan nilai progress sebenarnya
                backgroundColor: Colors.grey.shade300,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
              const SizedBox(height: 8),
              Text('4 / 10 tugas selesai', style: AppTextStyles.bodyText2), // Ganti dengan data progress
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyText2,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatType(String type) {
    // Mengubah snake_case menjadi Title Case
    return type.split('_').map((word) => word[0].toUpperCase() + word.substring(1)).join(' ');
  }
}