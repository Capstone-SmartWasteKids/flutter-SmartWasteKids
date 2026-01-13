import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/service/activity_service.dart';
import 'package:smartwaste/models/user_activity_model.dart';
import 'auth_provider.dart';

class ActivityProvider extends ChangeNotifier {
  final ActivityService _activityService = GetIt.I<ActivityService>();

  List<UserActivityWithDetails> _userActivities = [];
  List<Map<String, dynamic>> _leaderboard = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  List<UserActivityWithDetails> get userActivities => _userActivities;
  List<Map<String, dynamic>> get leaderboard => _leaderboard;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  /// Mengambil riwayat aktivitas untuk pengguna yang sedang login.
  Future<void> fetchUserActivities(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) return;

    _setLoadingState();
    try {
      _userActivities = await _activityService.getUserActivities(
        authProvider.user!.idUsers.toString(),
      );
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoadingState(false);
    }
  }

  /// Mengambil data papan peringkat.
  Future<void> fetchLeaderboard(BuildContext context) async {
    _setLoadingState();
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user == null) return;

      final token = await authProvider.getToken();
      if (token == null) {
        _errorMessage = 'Token tidak ditemukan';
        return;
      }
      _leaderboard = await _activityService.getLeaderboard();
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoadingState(false);
    }
  }

  /// Mencatat aktivitas baru
  Future<bool> logActivity(
      {required String userId, required int wasteId}) async {
    try {
      return await _activityService.logActivity(
          userId: userId, wasteId: wasteId);
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      return false;
    }
  }

  void _setLoadingState([bool loading = true]) {
    _isLoading = loading;
    notifyListeners();
  }
}
