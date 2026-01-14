// lib/pages/achievement/achievement_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/pages/achievement/achievement_detail_page.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class AchievementPage extends StatelessWidget {
  const AchievementPage({Key? key}) : super(key: key);

  // Helper untuk mengecek apakah sebuah achievement sudah dibuka oleh user
  bool _isUnlocked(
      Achievement achievement, List<UserAchievement> userAchievements) {
    return userAchievements.any((userAchievement) =>
        userAchievement.achievement.id == achievement.id &&
        userAchievement.isUnlocked);
  }

  Widget _buildAchievementList(BuildContext context,
      {required bool isUserAchievements}) {
    return Consumer<AchievementProvider>(
      builder: (context, provider, child) {
        // Tampilkan loading saat pertama kali mengambil data
        if (provider.isLoading &&
            (isUserAchievements
                ? provider.userAchievements.isEmpty
                : provider.allAchievements.isEmpty)) {
          return const Center(child: CircularProgressIndicator());
        }

        // Tampilkan pesan error jika terjadi kesalahan
        if (provider.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                provider.errorMessage!,
                style: AppTextStyles.bodyText1,
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final achievements = isUserAchievements
            ? provider.userAchievements
            : provider.allAchievements;

        // Tampilkan pesan jika daftar kosong
        if (achievements.isEmpty) {
          return Center(
            child: Text(
              isUserAchievements
                  ? 'Anda belum membuka pencapaian apa pun.'
                  : 'Belum ada pencapaian.',
              style: AppTextStyles.bodyText1,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            if (isUserAchievements) {
              // Perlu context untuk fetchUserAchievements
              // ignore: use_build_context_synchronously
              await provider.fetchUserAchievements(context);
            } else {
              await provider.fetchAllAchievements();
            }
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final achievement = isUserAchievements
                  ? (achievements[index] as UserAchievement).achievement
                  : achievements[index] as Achievement;
              final isUnlocked = isUserAchievements
                  ? (achievements[index] as UserAchievement).isUnlocked
                  : _isUnlocked(achievement, provider.userAchievements);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: isUnlocked
                        ? AppColors.primary.withOpacity(0.2)
                        : Colors.grey.shade300,
                    child: Icon(
                      Icons.emoji_events,
                      color: isUnlocked
                          ? AppColors.secondary
                          : Colors.grey.shade600,
                      size: 30,
                    ),
                    // TODO: Ganti dengan Image.network(achievement.iconUrl) jika ada URL
                  ),
                  title: Text(
                    achievement.title,
                    style: AppTextStyles.headline6.copyWith(
                      color:
                          isUnlocked ? AppColors.primary : Colors.grey.shade700,
                    ),
                  ),
                  subtitle: Text(
                    achievement.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyText2.copyWith(
                      color:
                          isUnlocked ? AppColors.primary : Colors.grey.shade600,
                    ),
                  ),
                  trailing: isUnlocked
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : const Icon(Icons.lock, color: Colors.grey),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AchievementDetailPage(
                          achievement: achievement,
                          isUnlocked: isUnlocked,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil data pencapaian user saat halaman dibuka
    useEffect(() {
      // Gunakan addPostFrameCallback untuk memastikan context sudah tersedia
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<AchievementProvider>(context, listen: false)
            .fetchUserAchievements(context);
      });
      return null;
    }, []);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pencapaian'),
          backgroundColor: AppColors.primary,
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Semua'),
              Tab(text: 'Saya'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAchievementList(context, isUserAchievements: false),
            _buildAchievementList(context, isUserAchievements: true),
          ],
        ),
      ),
    );
  }
}

// Fungsi useEffect sederhana untuk menjalankan efek sekali saat widget dibuat
// Di Flutter, ini biasanya dilakukan di initState atau dengan menggunakan
// widget stateful. Untuk StatelessWidget, kita bisa menggunakan helper seperti ini
// atau memindahkan logika ke parent widget.
void useEffect(VoidCallback effect, [List<Object>? keys]) {
  effect();
}
