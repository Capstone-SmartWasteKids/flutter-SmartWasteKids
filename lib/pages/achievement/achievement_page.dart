import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/achievement_model.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/providers/auth_provider.dart';

/// Halaman yang menampilkan semua pencapaian (achievements) yang bisa didapat pengguna.
/// Setiap pencapaian akan menunjukkan statusnya: sudah dibuka atau terkunci.
class AchievementPage extends StatefulWidget {
  const AchievementPage({super.key});

  @override
  State<AchievementPage> createState() => _AchievementPageState();
}

class _AchievementPageState extends State<AchievementPage> {
  @override
  void initState() {
    super.initState();
    // Memuat data pencapaian saat halaman pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.user?.idUsers.toString();
      if (userId != null) {
        // Muat semua pencapaian yang tersedia dan pencapaian user
        Provider.of<AchievementProvider>(context, listen: false)
            .fetchAchievements();
        Provider.of<AchievementProvider>(context, listen: false)
            .fetchUserAchievements(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  "Pencapaian Saya",
                  style:
                      AppTextStyles.heading1.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  "Selesaikan tantangan dan dapatkan penghargaan!",
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 30),

                // Daftar Pencapaian
                Consumer<AchievementProvider>(
                  builder: (context, provider, child) {
                    // 1. State: Loading
                    if (provider.isLoading) {
                      return const Center(
                        heightFactor: 10,
                        child:
                            CircularProgressIndicator(color: AppColors.white),
                      );
                    }

                    // 2. State: Data Kosong
                    if (provider.allAchievements.isEmpty) {
                      return Center(
                        heightFactor: 8,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Lottie.asset(
                              'assets/animations/trophy.json',
                              width: 200,
                              repeat: false,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              "Belum Ada Pencapaian",
                              style: AppTextStyles.heading3.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Pencapaian akan segera tersedia.",
                              style: AppTextStyles.body2.copyWith(
                                color: AppColors.white.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // 3. State: Ada Data
                    // Buat Set dari ID pencapaian yang sudah dibuka untuk pencarian yang cepat
                    final unlockedIds = provider.userAchievements
                        .map((ua) => ua.idPenghargaan)
                        .toSet();

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 3 / 4,
                      ),
                      itemCount: provider.allAchievements.length,
                      itemBuilder: (context, index) {
                        final achievement = provider.allAchievements[index];
                        final isUnlocked =
                            unlockedIds.contains(achievement.idPenghargaan);
                        return _buildAchievementCard(achievement, isUnlocked);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Membangun kartu untuk setiap item pencapaian.
  Widget _buildAchievementCard(Achievement achievement, bool isUnlocked) {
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
