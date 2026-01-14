// lib/service/leaderboard_service.dart

import 'package:smartwaste/core/network/api_service.dart';

/// Service untuk menangani papan peringkat dan riwayat.
class LeaderboardService {
  final ApiService _apiService;

  LeaderboardService(this._apiService);

  /// Mengambil data level sistem.
  Future<Map<String, dynamic>> getLevels() async {
    return _apiService.getLevels();
  }

  /// Mengambil data level pengguna saat ini.
  Future<Map<String, dynamic>> getUserLevel({required String token}) async {
    return _apiService.getUserLevel(token: token);
  }

  /// Mengambil data aktivitas (bisa untuk umum atau pengguna tertentu).
  Future<Map<String, dynamic>> getActivity({required String token}) async {
    return _apiService.getActivity(token: token);
  }

  /// Mengambil data papan peringkat.
  Future<Map<String, dynamic>> getLeaderboard({required String token}) async {
    return _apiService.getLeaderboard(token: token);
  }

  /// Mengambil riwayat pembuangan sampah pengguna.
  Future<Map<String, dynamic>> getHistoryWaste({required String token}) async {
    return _apiService.getHistoryWaste(token: token);
  }
}