// lib/pages/home/leaderboard_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/providers/leaderboard_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({Key? key}) : super(key: key);

  Widget _buildLeaderboardTile(LeaderboardEntry entry) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primary,
        child: Text(
          '${entry.rank}',
          style: AppTextStyles.button.copyWith(fontSize: 18),
        ),
      ),
      title: Text(entry.user.displayName),
      subtitle: Text('Level ${entry.user.levelId}'),
      trailing: Text(
        '${entry.totalPoints} Poin',
        style: AppTextStyles.headline6.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Papan Peringkat'),
        backgroundColor: AppColors.primary,
      ),
      body: Consumer<LeaderboardProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.leaderboard.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(provider.errorMessage!),
              ),
            );
          }

          if (provider.leaderboard.isEmpty) {
            return const Center(child: Text('Belum ada data peringkat.'));
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchLeaderboard(context),
            child: ListView.builder(
              itemCount: provider.leaderboard.length,
              itemBuilder: (context, index) {
                final entry = provider.leaderboard[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  elevation: 2,
                  child: _buildLeaderboardTile(entry),
                );
              },
            ),
          );
        },
      ),
    );
  }
}