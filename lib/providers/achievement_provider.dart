import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/service/achievement_service.dart';
import 'package:smartwaste/models/achievement_model.dart';
import 'package:smartwaste/models/user_achievement_model.dart';
import 'auth_provider.dart';

class AchievementProvider extends ChangeNotifier {
  final AchievementService _achievementService = GetIt.I<AchievementService>();

  List<Achievement> _allAchievements = [];
  List<UserAchievementWithDetails> _userAchievements = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  List<Achievement> get allAchievements => _allAchievements;
  List<UserAchievementWithDetails> get userAchievements => _userAchievements;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  /// Mengambil daftar semua penghargaan yang tersedia.
  Future<void> fetchAchievements() async {
    _setLoadingState();
    try {
      _allAchievements = await _achievementService.getAchievements();
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoadingState(false);
    }
  }

  /// Mengambil penghargaan yang telah dibuka oleh pengguna.
  Future<void> fetchUserAchievements(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) return;

    _setLoadingState();
    try {
      final token = await authProvider.getToken();
      if (token == null) {
        _errorMessage = 'Token tidak ditemukan';
        return;
      }
      _userAchievements = await _achievementService.getUserAchievements(
        authProvider.user!.idUsers.toString(),
      );
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoadingState(false);
    }
  }

  /// Membuka penghargaan baru untuk pengguna.
  Future<bool> unlockAchievement(
      BuildContext context, int achievementId) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) return false;

    try {
      final token = await authProvider.getToken();
      if (token == null) {
        _errorMessage = 'Token tidak ditemukan';
        return false;
      }
      final success = await _achievementService.unlockAchievement(
        userId: authProvider.user!.idUsers.toString(),
        achievementId: achievementId,
      );

      if (success) {
        // Perbarui daftar penghargaan user tanpa harus fetch ulang
        // (Asumsi API mengembalikan detail penghargaan yang baru diunlock)
        // Note: Service returns bool, so we can't get the new achievement details here
        // We might need to refetch or adjust the service
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Gagal membuka penghargaan';
        return false;
      }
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
