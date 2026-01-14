// lib/service/api.dart

import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/service/achievement_service.dart';
import 'package:smartwaste/service/auth_service.dart';
import 'package:smartwaste/service/education_service.dart';
import 'package:smartwaste/service/leaderboard_service.dart';
import 'package:smartwaste/service/prediction_service.dart';
import 'package:smartwaste/service/user_service.dart';
import 'package:smartwaste/service/waste_service.dart';

/// Kelas [Api] bertindak sebagai locator pusat untuk semua service.
/// Menginisialisasi [ApiService] sekali dan membagikannya ke semua service lainnya.
class Api {
  // Inisialisasi ApiService sekali untuk digunakan oleh semua service
  static final _apiService = ApiService();

  // Inisialisasi setiap service dengan instance ApiService yang sama
  static final authService = AuthService(_apiService);
  static final userService = UserService(_apiService);
  static final wasteService = WasteService(_apiService);
  static final achievementService = AchievementService(_apiService);
  static final educationService = EducationService(_apiService);
  static final leaderboardService = LeaderboardService(_apiService);
  static final predictionService = PredictionService(_apiService);
}