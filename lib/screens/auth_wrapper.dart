import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/pages/home/homepage.dart';
import 'package:smartwaste/pages/auth/login_page.dart';
// import 'package:smartwaste/screens/onboarding_screen.dart';
import 'package:smartwaste/core/storage/storage_service.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Tampilkan splash screen selama data pengguna dimuat
        if (authProvider.isLoading) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        // Jika pengguna sudah login, arahkan ke HomeScreen
        if (authProvider.isAuthenticated) {
          return const Homepage();
        }

        // Jika belum login, periksa apakah onboarding sudah selesai
        return FutureBuilder<bool>(
          future: StorageService.isOnboardingCompleted(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }
            // Jika onboarding belum selesai, tampilkan LoginPage
            if (snapshot.data == false) {
              return const LoginPage();
            }
            // Jika sudah, tampilkan LoginPage
            return const LoginPage();
          },
        );
      },
    );
  }
}
