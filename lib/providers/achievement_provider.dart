// lib/providers/achievement_provider.dart
import 'package:smartwaste/providers/auth_provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/service/api.dart';

class AchievementProvider with ChangeNotifier {
  List<Achievement> _allAchievements = [];
  List<UserAchievement> _userAchievements = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Achievement> get allAchievements => _allAchievements;
  List<UserAchievement> get userAchievements => _userAchievements;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> logActivity(BuildContext context, {required int wasteId}) async {
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      if (token == null) return;

      await Api.wasteService.logActivity(token: token, wasteId: wasteId);
      // Bisa tambahkan logika untuk refresh user points di AuthProvider/UserProvider
      // if (mounted) { ... }
    } catch (e) {
      _setError('Gagal mencatat aktivitas: $e');
    }
  }

  Future<void> fetchAllAchievements() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await Api.achievementService.getAchievements();
      if (response['success']) {
        _allAchievements = (response['data'] as List)
            .map((json) => Achievement.fromJson(json))
            .toList();
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat pencapaian: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserAchievements(BuildContext context) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response =
          await Api.achievementService.getUserAchievements(token: token);
      if (response['success']) {
        _userAchievements = (response['data'] as List)
            .map((json) => UserAchievement.fromJson(json))
            .toList();
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat pencapaian user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
