// lib/pages/profile/history_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  // LOGIKA: Fungsi untuk memformat tanggal tetap sama
  String _formatDate(DateTime date) {
    return '${date.day}-${date.month}-${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // LOGIKA: Consumer untuk UserProvider dipertahankan
    return Consumer<UserProvider>(
      builder: (context, provider, child) {
        // UI: Gunakan Scaffold dengan Stack untuk background gradien
        return Scaffold(
          body: Stack(
            children: [
              // UI: Latar belakang gradien hijau tua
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
              // UI: Elemen dekoratif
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

              // UI: Tombol kembali di pojok kiri atas
              SafeArea(
                child: Positioned(
                  top: 8,
                  left: 8,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              // Konten Utama
              SafeArea(
                child: Column(
                  children: [
                    // UI: Judul halaman
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'Riwayat Aktivitas',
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
                        'Lihat semua kontribusi kamu untuk bumi',
                        style: AppTextStyles.bodyText1.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // LOGIKA: Logika untuk loading, error, dan data dipertahankan
                    Expanded(
                      child: RefreshIndicator(
                        // LOGIKA: onRefresh tetap sama
                        onRefresh: () => provider.fetchActivities(context),
                        // UI: Sesuaikan warna indicator
                        color: Colors.white,
                        child: _buildActivityList(provider),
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

  // Widget helper untuk membangun daftar aktivitas
  Widget _buildActivityList(UserProvider provider) {
    // LOGIKA: Kondisional untuk loading, error, dan data kosong dipertahankan
    if (provider.isLoadingActivities && provider.activities.isEmpty) {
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

    if (provider.activities.isEmpty) {
      return Center(
        // UI: Ubah warna teks kosong
        child: Text(
          'Belum ada riwayat aktivitas.',
          style: AppTextStyles.bodyText1.copyWith(color: Colors.white),
        ),
      );
    }

    // LOGIKA: ListView.builder dan itemCount tetap sama
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      itemCount: provider.activities.length,
      itemBuilder: (context, index) {
        // LOGIKA: Pengambilan data activity tetap sama
        final activity = provider.activities[index];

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
          child: Row(
            children: [
              // UI: Avatar untuk poin
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '+${activity.pointsEarned}',
                    style: AppTextStyles.button.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // UI: Informasi aktivitas
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Membuang ${activity.wasteItem.name}',
                      // UI: Ubah gaya teks judul
                      style: AppTextStyles.headline6.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dapat ${activity.pointsEarned} poin • ${_formatDate(activity.createdAt)}',
                      // UI: Ubah gaya teks subtitle
                      style: AppTextStyles.bodyText2.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              // UI: Ikon item sampah
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
