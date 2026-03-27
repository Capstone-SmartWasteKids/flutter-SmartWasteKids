import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/achievement_model.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/widgets/loading_indicator.dart';

class AchievementPage extends StatefulWidget {
  const AchievementPage({Key? key}) : super(key: key);

  @override
  State<AchievementPage> createState() => _AchievementPageState();
}

class _AchievementPageState extends State<AchievementPage> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Load achievements when the page is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AchievementProvider>(context, listen: false).getAchievements();
      Provider.of<AchievementProvider>(context, listen: false).getUserAchievements();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Text(
                      "Pencapaian",
                      style: AppTextStyles.heading2.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.accentYellow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Consumer<AchievementProvider>(
                        builder: (context, achievementProvider, child) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star,
                                color: AppColors.primaryGreen,
                                size: 20,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "${achievementProvider.getTotalPointsFromAchievements()}",
                                style: AppTextStyles.body1.copyWith(
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              
              // Tabs
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: AppColors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  labelColor: AppColors.white,
                  unselectedLabelColor: AppColors.white.withOpacity(0.7),
                  labelStyle: AppTextStyles.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  tabs: const [
                    Tab(text: "Semua"),
                    Tab(text: "Tercapai"),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildAllAchievements(),
                    _buildUnlockedAchievements(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllAchievements() {
    return Consumer<AchievementProvider>(
      builder: (context, achievementProvider, child) {
        if (achievementProvider.isLoading) {
          return const LoadingIndicator(message: "Memuat pencapaian...");
        }
        
        final achievements = achievementProvider.achievements;
        
        if (achievements.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  color: AppColors.white.withOpacity(0.7),
                  size: 60,
                ),
                const SizedBox(height: 15),
                Text(
                  "Belum ada pencapaian",
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            return _buildAchievementCard(achievement);
          },
        );
      },
    );
  }

  Widget _buildUnlockedAchievements() {
    return Consumer<AchievementProvider>(
      builder: (context, achievementProvider, child) {
        if (achievementProvider.isLoading) {
          return const LoadingIndicator(message: "Memuat pencapaian...");
        }
        
        final achievements = achievementProvider.userAchievements
            .where((achievement) => achievement.isUnlocked)
            .toList();
        
        if (achievements.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline,
                  color: AppColors.white.withOpacity(0.7),
                  size: 60,
                ),
                const SizedBox(height: 15),
                Text(
                  "Belum ada pencapaian yang terbuka",
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Selesaikan lebih banyak aktivitas untuk membuka pencapaian",
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.white.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            return _buildAchievementCard(achievement);
          },
        );
      },
    );
  }

  Widget _buildAchievementCard(Achievement achievement) {
    final progress = achievement.currentProgress ?? 0;
    final progressPercentage = achievement.targetCount > 0 
        ? (progress / achievement.targetCount).clamp(0.0, 1.0)
        : 0.0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: achievement.isUnlocked 
            ? AppColors.white.withOpacity(0.9)
            : AppColors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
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
                  ? AppColors.accentYellow.withOpacity(0.3)
                  : AppColors.grey.withOpacity(0.3),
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
                          ? AppColors.primaryGreen.withOpacity(0.8)
                          : AppColors.grey.withOpacity(0.8),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                
                // Progress Bar
                if (!achievement.isUnlocked) ...[
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progressPercentage,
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
                        "Progress: $progress/${achievement.targetCount}",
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
                ] else ...[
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
    );
  }
}