import 'package:flutter/material.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/detect/ar_mode_page.dart';
import 'package:smartwaste/pages/detect/camera_page.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:lottie/lottie.dart';

/// Halaman untuk memilih metode deteksi sampah.
/// Pengguna dapat memilih antara Kamera, Galeri, atau Mode AR.
class DetectionChoicePage extends StatelessWidget {
  const DetectionChoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Deteksi Sampah",
                  style: AppTextStyles.heading1.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  "Pilih metode untuk mengidentifikasi jenis sampah.",
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 40),

                // Pilihan Metode
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Animasi
                      Lottie.asset(
                        'assets/animations/scan.json',
                        height: 200,
                        repeat: true,
                      ),
                      const SizedBox(height: 40),

                      // Tombol Kamera
                      _buildChoiceCard(
                        context,
                        title: "Gunakan Kamera",
                        description: "Ambil foto sampah langsung",
                        icon: Icons.camera_alt,
                        onTap: () => _navigateToCamera(context),
                      ),
                      const SizedBox(height: 20),

                      // Tombol Galeri
                      _buildChoiceCard(
                        context,
                        title: "Pilih dari Galeri",
                        description: "Pilih foto yang sudah ada",
                        icon: Icons.photo_library,
                        onTap: () => _navigateToGallery(context),
                      ),
                      const SizedBox(height: 20),

                      // Tombol Mode AR
                      _buildChoiceCard(
                        context,
                        title: "Mode AR",
                        description: "Deteksi dengan Augmented Reality",
                        icon: Icons.view_in_ar,
                        onTap: () => _navigateToAR(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primaryGreen, size: 30),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.heading3.copyWith(
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: AppTextStyles.body2.copyWith(color: AppColors.grey),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  void _navigateToCamera(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CameraPage()),
    );
  }

  void _navigateToGallery(BuildContext context) {
    // TODO: Implementasikan logika untuk memilih dari galeri
    // Saat ini, kita akan menampilkan pesan bahwa fitur ini akan segera hadir.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur galeri akan segera hadir!'),
        backgroundColor: AppColors.accentYellow,
      ),
    );
  }

  void _navigateToAR(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ARModePage()),
    );
  }
}