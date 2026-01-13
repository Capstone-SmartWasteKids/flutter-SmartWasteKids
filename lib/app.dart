import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/core/storage/storage_service.dart';
import 'package:smartwaste/pages/auth/login_page.dart';
import 'package:smartwaste/pages/home/homepage.dart';
// import 'package:smartwaste/pages/onboarding/onboarding_screen.dart';
// import 'package:smartwaste/pages/splash/splash_screen.dart';
import 'package:smartwaste/providers/auth_provider.dart';

/// Root widget of the application.
///
/// This widget sets up the [MaterialApp] and defines the initial routing logic
/// through the [AppInitializer] widget. It separates the app's theme and
/// configuration from the logic that determines which screen to display first.
class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartWasteKids',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        fontFamily: 'Poppins',
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // Menggunakan AppInitializer untuk menangani logika awal aplikasi.
      // Ini lebih bersih dan kuat daripada meletakkan logika langsung di sini.
      home: const AppInitializer(),
      // Tetap mendefinisikan rute bernama untuk navigasi dalam aplikasi.
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const Homepage(),
      },
    );
  }
}

/// Widget yang menangani status awal aplikasi.
///
/// Widget ini memeriksa status autentikasi dan menampilkan layar yang sesuai.
class AppInitializer extends StatelessWidget {
  const AppInitializer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Gunakan Consumer untuk mendengarkan perubahan di AuthProvider.
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Saat AuthProvider sedang memeriksa sesi pengguna yang tersimpan, tampilkan LoginPage.
        if (authProvider.isLoading) {
          return const LoginPage();
        }

        // Jika pengguna sudah terautentikasi, tampilkan Homepage.
        if (authProvider.isAuthenticated) {
          return const Homepage();
        }

        // Jika tidak, pengguna belum login, tampilkan LoginPage.
        return const LoginPage();
      },
    );
  }
}
