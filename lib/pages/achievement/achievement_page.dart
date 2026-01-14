// lib/pages/achievement/achievement_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/pages/achievement/achievement_detail_page.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class AchievementPage extends StatelessWidget {
  const AchievementPage({super.key});

  // LOGIKA: Helper untuk mengecek apakah achievement sudah dibuka dipertahankan
  bool _isUnlocked(
      Achievement achievement, List<UserAchievement> userAchievements) {
    return userAchievements.any((userAchievement) =>
        userAchievement.achievement.id == achievement.id &&
        userAchievement.isUnlocked);
  }

  // LOGIKA: Fungsi useEffect yang Anda berikan dipertahankan
  void useEffect(VoidCallback effect, [List<Object>? keys]) {
    effect();
  }

  // UI: Widget helper untuk membuat tab yang sesuai tema
  Widget _buildTab({required String text, required bool isSelected}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: isSelected
            ? Colors.white.withValues(alpha: 0.2)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color:
              isSelected ? Colors.white : Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color:
              isSelected ? Colors.white : Colors.white.withValues(alpha: 0.7),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildAchievementList(BuildContext context,
      {required bool isUserAchievements}) {
    return Consumer<AchievementProvider>(
      builder: (context, provider, child) {
        // LOGIKA: Kondisional untuk loading, error, dan data kosong dipertahankan
        if (provider.isLoading &&
            (isUserAchievements
                ? provider.userAchievements.isEmpty
                : provider.allAchievements.isEmpty)) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.white));
        }

        if (provider.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                provider.errorMessage!,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final achievements = isUserAchievements
            ? provider.userAchievements
            : provider.allAchievements;

        if (achievements.isEmpty) {
          return Center(
            child: Text(
              isUserAchievements
                  ? 'Anda belum membuka pencapaian apa pun.'
                  : 'Belum ada pencapaian.',
              style: AppTextStyles.bodyText1.copyWith(color: Colors.white),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            if (isUserAchievements) {
              await provider.fetchUserAchievements(context);
            } else {
              await provider.fetchAllAchievements();
            }
          },
          color: Colors.white,
          child: ListView.builder(
            padding:
                const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final achievement = isUserAchievements
                  ? (achievements[index] as UserAchievement).achievement
                  : achievements[index] as Achievement;
              final isUnlocked = isUserAchievements
                  ? (achievements[index] as UserAchievement).isUnlocked
                  : _isUnlocked(achievement, provider.userAchievements);

              // UI: Ganti Card dengan Container kustom
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isUnlocked
                      ? Colors.white.withValues(alpha: 0.15)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isUnlocked
                        ? Colors.white.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    // UI: Avatar untuk ikon achievement
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: isUnlocked
                            ? Colors.white.withValues(alpha: 0.2)
                            : Colors.grey.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.emoji_events_outlined,
                        color: isUnlocked
                            ? const Color(0xFFFFD700) // Gold color for unlocked
                            : Colors.grey,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // UI: Informasi achievement
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            achievement.title,
                            // UI: Ubah gaya teks judul
                            style: AppTextStyles.headline6.copyWith(
                              color: isUnlocked ? Colors.white : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            achievement.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            // UI: Ubah gaya teks deskripsi
                            style: AppTextStyles.bodyText2.copyWith(
                              color: isUnlocked
                                  ? Colors.white.withValues(alpha: 0.8)
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // UI: Ikon status terkunci/buka
                    Icon(
                      isUnlocked ? Icons.check_circle : Icons.lock_outlined,
                      color: isUnlocked
                          ? const Color(0xFF4CAF50) // Green for unlocked
                          : Colors.grey,
                      size: 28,
                    ),
                  ],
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
    // LOGIKA: Panggil useEffect di dalam build untuk menjalankan efek sekali
    // Catatan: Ini tidak efisien karena akan dipanggil setiap rebuild.
    // Solusi yang lebih baik adalah menggunakan StatefulWidget dan initState.
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<AchievementProvider>(context, listen: false)
            .fetchUserAchievements(context);
      });
      return null;
    }, []);

    return Consumer<AchievementProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: Stack(
            children: [
              // UI: Latar belakang gradien
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF0D3D0D),
                      Color(0xFF1A5C1A),
                      Color(0xFF2E7D32),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              // UI: Elemen dekoratif
              Positioned(
                top: -100,
                right: -100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: -50,
                left: -100,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),

              // Konten Utama
              SafeArea(
                child: Column(
                  children: [
                    // UI: Judul halaman
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'Pencapaian',
                        style: AppTextStyles.headline1.copyWith(
                          fontSize: 32,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              offset: const Offset(0, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        'Lihat semua badge yang telah kamu buka!',
                        style: AppTextStyles.bodyText1.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // UI: Tab Bar kustom
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                // LOGIKA: Ganti tab ke "Semua"
                                // Implementasi perubahan tab memerlukan state management
                                // Untuk saat ini, kita biarkan statis
                              },
                              child: _buildTab(text: 'Semua', isSelected: true),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                // LOGIKA: Ganti tab ke "Saya"
                                // Implementasi perubahan tab memerlukan state management
                                // Untuk saat ini, kita biarkan statis
                              },
                              child: _buildTab(text: 'Saya', isSelected: false),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // LOGIKA: Tampilkan konten tab
                    // Untuk saat ini, kita tampilkan tab "Saya" sebagai default
                    Expanded(
                      child: _buildAchievementList(context,
                          isUserAchievements: true),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
