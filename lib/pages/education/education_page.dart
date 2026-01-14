// lib/pages/education/education_page.dart

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; // 1. Impor Lottie
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/pages/education/education_detail_page.dart';
import 'package:smartwaste/providers/education_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class EducationPage extends StatelessWidget {
  const EducationPage({super.key});

  // Widget helper untuk membangun daftar konten
  Widget _buildContentList(EducationProvider provider) {
    // LOGIKA: Kondisional untuk loading, error, dan data kosong dipertahankan
    if (provider.isLoading && provider.contents.isEmpty) {
      // UI: Ubah warna loading indicator
      return const Center(
          child: CircularProgressIndicator(color: Colors.white));
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          // UI: Ubah warna teks error
          child: Text(
            provider.errorMessage!,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (provider.contents.isEmpty) {
      return Center(
        // UI: Ubah warna teks kosong
        child: Text(
          'Belum ada konten edukasi.',
          style: AppTextStyles.bodyText1.copyWith(color: Colors.white),
        ),
      );
    }

    // LOGIKA: ListView.builder dan itemCount tetap sama
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      itemCount: provider.contents.length,
      itemBuilder: (context, index) {
        // LOGIKA: Pengambilan data content tetap sama
        final content = provider.contents[index];

        // UI: Ganti Card dengan Container kustom
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: ListTile(
            // LOGIKA: Struktur ListTile dan onTap dipertahankan
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.menu_book, color: Colors.white),
            ),
            title: Text(
              content.title,
              // UI: Ubah gaya teks judul
              style: AppTextStyles.headline6.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              content.category,
              // UI: Ubah gaya teks subtitle
              style: AppTextStyles.bodyText2.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white,
              size: 16,
            ),
            // LOGIKA: Navigasi ke detail page tetap sama
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EducationDetailPage(content: content),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // LOGIKA: Consumer untuk EducationProvider dipertahankan
    return Consumer<EducationProvider>(
      builder: (context, provider, child) {
        // UI: Gunakan Scaffold dengan Stack untuk background gradien
        return Scaffold(
          body: Stack(
            children: [
              // Latar belakang gradien
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF0D3D0D),
                      Color(0xFF1A5C1A),
                      Color(0xFF2E7D32),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              // Elemen dekoratif
              Positioned(
                top: -100,
                right: -100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: -50,
                left: -100,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),

              // Konten Utama
              SafeArea(
                child: Column(
                  children: [
                    // UI: Tambahkan animasi Lottie
                    Lottie.asset(
                      'assets/animations/Learning.json',
                      width: 200,
                      height: 200,
                      repeat: true,
                    ),
                    // UI: Tambahkan judul
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        'Edukasi Sampah',
                        style: AppTextStyles.headline1.copyWith(
                          fontSize: 32,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              offset: const Offset(0, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        'Pelajari lebih lanjut tentang pengelolaan sampah',
                        style: AppTextStyles.bodyText1.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // LOGIKA: Logika untuk loading, error, dan data dipertahankan
                    Expanded(
                      child: RefreshIndicator(
                        // LOGIKA: onRefresh tetap sama
                        onRefresh: () => provider.fetchContents(),
                        // UI: Sesuaikan warna indicator
                        color: Colors.white,
                        child: _buildContentList(provider),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
