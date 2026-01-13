import 'package:smartwaste/models/user_activity_model.dart';

abstract class ActivityService {
  /// Mengambil riwayat aktivitas user.
  Future<List<UserActivityWithDetails>> getUserActivities(String userId);

  /// Mencatat aktivitas baru (misalnya, setelah prediksi sampah berhasil).
  Future<bool> logActivity({required String userId, required int wasteId});

  /// Mengambil data leaderboard.
  Future<List<Map<String, dynamic>>> getLeaderboard();
}