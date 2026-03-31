import 'package:get_it/get_it.dart';
import 'package:smartwaste/service/auth_service.dart';
import 'package:smartwaste/service/user_service.dart';
import 'package:smartwaste/service/waste_service.dart';
import 'package:smartwaste/service/activity_service.dart';
import 'package:smartwaste/service/achievement_service.dart';
import 'package:smartwaste/service/education_service.dart';

// Import semua implementasi service
import 'package:smartwaste/service/impl/auth_service_impl.dart';
import 'package:smartwaste/service/impl/user_service_impl.dart';
import 'package:smartwaste/service/impl/waste_service_impl.dart';
import 'package:smartwaste/service/impl/activity_service_impl.dart';
import 'package:smartwaste/service/impl/achievement_service_impl.dart';
import 'package:smartwaste/service/impl/education_service_impl.dart';

// Service yang bergantung pada service lain
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/core/storage/storage_service.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  // --- Core Services ---
  locator.registerLazySingleton<ApiService>(() => ApiService());
  locator.registerLazySingleton<StorageService>(() => StorageService());

  // --- Feature Services ---
  // Kita register interface ke implementasinya.
  locator.registerLazySingleton<AuthService>(
    () => AuthServiceImpl(
      apiService: locator<ApiService>(),
      storageService: locator<StorageService>(),
    ),
  );

  locator.registerLazySingleton<UserService>(
    () => UserServiceImpl(
      apiService: locator<ApiService>(),
    ),
  );

  locator.registerLazySingleton<WasteService>(
    () => WasteServiceImpl(
      apiService: locator<ApiService>(),
    ),
  );

  locator.registerLazySingleton<ActivityService>(
    () => ActivityServiceImpl(
      apiService: locator<ApiService>(),
    ),
  );

  locator.registerLazySingleton<AchievementService>(
    () => AchievementServiceImpl(
      apiService: locator<ApiService>(),
    ),
  );

  locator.registerLazySingleton<EducationService>(
    () => EducationServiceImpl(
      apiService: locator<ApiService>(),
    ),
  );
}