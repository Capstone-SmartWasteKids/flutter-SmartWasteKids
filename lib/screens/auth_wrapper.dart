import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/pages/home/homepage.dart';
import 'package:smartwaste/pages/auth/login_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Loading saat cek token / session
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Sudah login
        if (authProvider.isAuthenticated) {
          return const Homepage();
        }

        // Belum login
        return const LoginPage();
      },
    );
  }
}
