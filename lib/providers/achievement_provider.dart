import 'package:flutter/material.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/core/storage/storage_service.dart';
import 'package:smartwaste/service/achievement_service.dart';
import 'package:smartwaste/models/achievement_model.dart';
import 'package:smartwaste/models/user_activity_model.dart';

class AchievementProvider with ChangeNotifier {
  final AchievementService _achievementService = AchievementService();
  
  List<Achievement> _achievements = [];
  List<Achievement> _userAchievements = [];
  List<Achievement> _newlyUnlockedAchievements = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  // Getters
  List<Achievement> get achievements => _achievements;
  List<Achievement> get userAchievements => _userAchievements;
  List<Achievement> get newlyUnlockedAchievements => _newlyUnlockedAchievements;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Get all achievements
  Future<void> getAchievements() async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      _achievements = await _achievementService.getAchievements();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading achievements: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Get user achievements
  Future<void> getUserAchievements() async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final userData = await StorageService.getUserData();
      final token = await StorageService.getToken();
      
      if (userData['userId'] == null || token == null) {
        _errorMessage = 'User not authenticated';
        notifyListeners();
        return;
      }
      
      _userAchievements = await _achievementService.getUserAchievements(
        userId: userData['userId']!,
        token: token,
      );
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading user achievements: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Check and unlock achievements
  Future<void> checkAndUnlockAchievements(List<UserActivity> userActivities) async {
    _setLoading(true);
    _errorMessage = null;
    _newlyUnlockedAchievements = [];
    
    try {
      final userData = await StorageService.getUserData();
      final token = await StorageService.getToken();
      
      if (userData['userId'] == null || token == null) {
        _errorMessage = 'User not authenticated';
        notifyListeners();
        return;
      }
      
      final achievementsWithProgress = await _achievementService.checkAndUnlockAchievements(
        userId: userData['userId']!,
        token: token,
        userActivities: userActivities,
      );
      
      // Check for newly unlocked achievements
      for (final achievement in achievementsWithProgress) {
        if (achievement.isUnlocked && 
            !_userAchievements.any((a) => a.achievementId == achievement.achievementId && a.isUnlocked)) {
          _newlyUnlockedAchievements.add(achievement);
        }
      }
      
      _userAchievements = achievementsWithProgress;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error checking achievements: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Clear newly unlocked achievements
  void clearNewlyUnlockedAchievements() {
    _newlyUnlockedAchievements = [];
    notifyListeners();
  }
  
  // Get achievement by ID
  Achievement? getAchievementById(int achievementId) {
    try {
      return _achievements.firstWhere((achievement) => achievement.achievementId == achievementId);
    } catch (e) {
      return null;
    }
  }
  
  // Get total points from unlocked achievements
  int getTotalPointsFromAchievements() {
    return _userAchievements
        .where((achievement) => achievement.isUnlocked)
        .fold(0, (sum, achievement) => sum + achievement.rewardPoints);
  }
  
  // Get achievement progress percentage
  double getAchievementProgress(Achievement achievement) {
    if (achievement.targetCount <= 0) return 0.0;
    return (achievement.currentProgress ?? 0) / achievement.targetCount;
  }
  
  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}