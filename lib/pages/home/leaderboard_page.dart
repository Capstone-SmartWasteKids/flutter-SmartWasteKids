// lib/pages/home/leaderboard_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/providers/leaderboard_provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  // Warna untuk peringkat 3 besar
  static const Color _goldColor = Color(0xFFFFD700);
  static const Color _silverColor = Color(0xFFC0C0C0);
  static const Color _bronzeColor = Color(0xFFCD7F32);

  // Widget untuk membuat tile peringkat yang keren
  Widget _buildLeaderboardTile(
      BuildContext context, LeaderboardEntry entry, String? currentUserId) {
    final isCurrentUser = entry.user.id == currentUserId;

    // Tentukan warna latar belakang berdasarkan peringkat
    Color rankColor = Colors.white.withValues(alpha: 0.1);
    Color rankTextColor = Colors.white;
    IconData? rankIcon;

    if (entry.rank == 1) {
      rankColor = _goldColor.withValues(alpha: 0.2);
      rankTextColor = _goldColor;
      rankIcon = Icons.emoji_events;
    } else if (entry.rank == 2) {
      rankColor = _silverColor.withValues(alpha: 0.2);
      rankTextColor = _silverColor;
      rankIcon = Icons.emoji_events_outlined;
    } else if (entry.rank == 3) {
      rankColor = _bronzeColor.withValues(alpha: 0.2);
      rankTextColor = _bronzeColor;
      rankIcon = Icons.workspace_premium_outlined;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: rankColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrentUser
              ? Colors.white
              : Colors.white.withValues(alpha: 0.2),
          width: isCurrentUser ? 2.0 : 1.0,
        ),
        boxShadow: isCurrentUser
            ? [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ]
            : null,
      ),
      child: Row(
        children: [
          // Nomor Peringkat
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: rankTextColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '${entry.rank}',
                  style: AppTextStyles.button.copyWith(
                    fontSize: 18,
                    color: rankTextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (rankIcon != null)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Icon(
                      rankIcon,
                      color: rankTextColor,
                      size: 16,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Foto Profil dan Nama
          Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                  backgroundImage: entry.user.profileImageUrl != null
                      ? NetworkImage(entry.user.profileImageUrl!)
                      : null,
                  child: entry.user.profileImageUrl == null
                      ? const Icon(Icons.person, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.user.displayName,
                        style: AppTextStyles.headline6.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Level ${entry.user.levelId}',
                        style: AppTextStyles.bodyText2.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Poin
          Text(
            '${entry.totalPoints}',
            // PERBAIKAN 1: Ganti 'headline5' dengan 'headline6' yang umumnya ada
            style: AppTextStyles.headline6.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20, // Tambahkan ukuran font agar tetap menonjol
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'Poin',
            style: AppTextStyles.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk podium 3 besar
  Widget _buildTopThreePodium(List<LeaderboardEntry> leaderboard) {
    if (leaderboard.length < 3) return const SizedBox.shrink();

    final first = leaderboard[0];
    final second = leaderboard[1];
    final third = leaderboard[2];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Peringkat 2
          _buildPodiumItem(second, 2, _silverColor, 100),
          // Peringkat 1
          _buildPodiumItem(first, 1, _goldColor, 120),
          // Peringkat 3
          _buildPodiumItem(third, 3, _bronzeColor, 80),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(
      LeaderboardEntry entry, int rank, Color color, double height) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: color.withValues(alpha: 0.2),
          backgroundImage: entry.user.profileImageUrl != null
              ? NetworkImage(entry.user.profileImageUrl!)
              : null,
          child: entry.user.profileImageUrl == null
              ? const Icon(Icons.person, color: Colors.white, size: 30)
              : null,
        ),
        const SizedBox(height: 8),
        Text(
          entry.user.displayName,
          style: AppTextStyles.bodyText2.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Container(
          width: 60,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: Center(
            child: Text(
              '$rank',
              // PERBAIKAN 2: Ganti 'headline4' dengan 'headline6' yang umumnya ada
              style: AppTextStyles.headline6.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 24, // Tambahkan ukuran font agar tetap menonjol
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LeaderboardProvider>(
      builder: (context, provider, child) {
        return Consumer<UserProvider>(
          builder: (context, userProvider, child) {
            // PERBAIKAN 3: Ganti 'user' dengan 'profile' berdasarkan kode di dashboard_page.dart
            final currentUserId = userProvider.profile?.id;

            return Scaffold(
              body: Stack(
                children: [
                  // Latar belakang gradien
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
                  // Elemen dekoratif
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
                        // Judul
                        Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text(
                            'Papan Peringkat',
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
                            'Lihat siapa saja Sobat Hijau terbaik!',
                            style: AppTextStyles.bodyText1.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        // LOGIKA: Logika untuk loading, error, dan data dipertahankan
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () => provider.fetchLeaderboard(context),
                            color: Colors.white,
                            child: _buildContentList(provider, currentUserId),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildContentList(
      LeaderboardProvider provider, String? currentUserId) {
    if (provider.isLoading && provider.leaderboard.isEmpty) {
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

    if (provider.leaderboard.isEmpty) {
      return Center(
        child: Text(
          'Belum ada data peringkat.',
          style: AppTextStyles.bodyText1.copyWith(color: Colors.white),
        ),
      );
    }

    // Tampilkan podium untuk 3 besar
    final topThree = provider.leaderboard.take(3).toList();
    final restOfList = provider.leaderboard.skip(3).toList();

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: 1 + restOfList.length, // 1 for podium
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildTopThreePodium(topThree);
        }
        final entryIndex = index - 1;
        final entry = restOfList[entryIndex];
        // Sesuaikan peringkat untuk daftar sisanya
        final adjustedEntry = LeaderboardEntry(
          user: entry.user,
          rank: entryIndex + 4, // Peringkat dimulai dari 4
          totalPoints: entry.totalPoints,
        );
        return _buildLeaderboardTile(context, adjustedEntry, currentUserId);
      },
    );
  }
}
