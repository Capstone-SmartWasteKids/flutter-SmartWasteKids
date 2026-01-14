// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/pages/auth/login_page.dart';
import 'package:smartwaste/pages/home/home_page.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/providers/providers.dart';
import 'package:smartwaste/theme/app_theme.dart';

// Fungsi main untuk menjalankan aplikasi
void main() async {
  // Pastikan binding Flutter sudah terinisialisasi
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase
  await Firebase.initializeApp();

  // Jalankan aplikasi
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: MaterialApp(
        title: 'SmartWaste Kids',

        // --- BARIS INI YANG MENYEMBUNYIKAN BANNER DEBUG ---
        debugShowCheckedModeBanner: false,
        // ----------------------------------------------------

        // Gunakan tema yang sudah kita buat
        theme: AppTheme.themeData,

        // Halaman awal aplikasi, akan ditentukan oleh AuthWrapper
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Tampilkan indikator loading saat proses autentikasi sedang berjalan
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Jika pengguna terautentikasi, tampilkan HomePage
        if (authProvider.isAuthenticated) {
          return const HomePage();
        }

        // Jika tidak, tampilkan LoginPage
        return const LoginPage();
      },
    );
  }
}
