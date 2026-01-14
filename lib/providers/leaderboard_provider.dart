// lib/providers/leaderboard_provider.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/service/api.dart';

import 'package:smartwaste/providers/auth_provider.dart';

class LeaderboardProvider with ChangeNotifier {
  List<Level> _levels = [];
  Level? _userLevel;
  List<LeaderboardEntry> _leaderboard = [];
  List<UserActivity> _history = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Level> get levels => _levels;
  Level? get userLevel => _userLevel;
  List<LeaderboardEntry> get leaderboard => _leaderboard;
  List<UserActivity> get history => _history;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> fetchLevels() async {
    try {
      final response = await Api.leaderboardService.getLevels();
      if (response['success']) {
        _levels = (response['data'] as List)
            .map((json) => Level.fromJson(json))
            .toList();
      }
    } catch (e) {
      _setError('Gagal memuat level: $e');
    }
  }

  Future<void> fetchUserLevel(BuildContext context) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await Api.leaderboardService.getUserLevel(token: token);
      if (response['success']) {
        _userLevel = Level.fromJson(response['data']);
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat level user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchLeaderboard(BuildContext context) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response =
          await Api.leaderboardService.getLeaderboard(token: token);
      if (response['success']) {
        _leaderboard = (response['data'] as List)
            .map((json) => LeaderboardEntry.fromJson(json))
            .toList();
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat papan peringkat: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getHistoryWaste(BuildContext context) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    try {
      final response =
          await Api.leaderboardService.getHistoryWaste(token: token);
      if (response['success']) {
        _history = (response['data'] as List)
            .map((json) => UserActivity.fromJson(json))
            .toList();
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat riwayat: $e');
    }
  }
}
