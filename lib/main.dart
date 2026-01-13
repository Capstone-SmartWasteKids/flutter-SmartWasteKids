import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // 1. Import Firebase Core
import 'package:provider/provider.dart';
import 'package:smartwaste/service/service_locator.dart';

// Import Services
import 'package:smartwaste/service/auth_service.dart';
import 'package:smartwaste/service/user_service.dart';
import 'package:smartwaste/service/waste_service.dart';
import 'package:smartwaste/service/activity_service.dart';
import 'package:smartwaste/service/achievement_service.dart';
import 'package:smartwaste/service/education_service.dart';

// Import Providers
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/providers/waste_provider.dart';
import 'package:smartwaste/providers/activity_provider.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/providers/education_provider.dart';

// Import App
import 'package:smartwaste/app.dart';

// Import Screens
import 'package:smartwaste/screens/auth_wrapper.dart';

// 2. Fungsi main menjadi async untuk menjalankan inisialisasi asinkron
Future<void> main() async {
  // 3. Pastikan Flutter binding sudah diinisialisasi sebelum operasi asinkron lainnya
  WidgetsFlutterBinding.ensureInitialized();

  // 4. Inisialisasi Firebase
  await Firebase.initializeApp();

  // 5. Inisialisasi service locator (untuk dependency injection)
  await setupLocator();

  // 6. Jalankan aplikasi
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Suntikkan service dari locator ke dalam provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(locator.get<AuthService>()),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => WasteProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ActivityProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AchievementProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => EducationProvider(),
        ),
      ],
      child: const App(),
    );
  }
}
