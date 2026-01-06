import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/detect/ar_mode_page.dart';
import 'package:smartwaste/pages/detect/camera_page.dart';
import 'package:smartwaste/widgets/custom_button.dart';

class DetectionChoicePage extends StatelessWidget {
  const DetectionChoicePage({Key? key}) : super(key: key);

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
                // Header
                Row(
                  children: [
                    Text(
                      "Deteksi Sampah",
                      style: AppTextStyles.heading1.copyWith(color: AppColors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Subtitle
                Text(
                  "Pilih mode deteksi untuk memulai",
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 40),

                // Pilihan Mode
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Pilihan Kamera
                      _buildModeChoiceCard(
                        context,
                        title: "Mode Kamera",
                        description: "Ambil foto dan deteksi jenis sampah",
                        animationAsset: 'assets/animations/Scanning.json',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CameraPage()),
                          );
                        },
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Pilihan AR
                      _buildModeChoiceCard(
                        context,
                        title: "Mode AR",
                        description: "Deteksi real-time dengan kamera",
                        animationAsset: 'assets/animations/Scan Matrix.json',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ArModePage()),
                          );
                        },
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

  Widget _buildModeChoiceCard(
    BuildContext context, {
    required String title,
    required String description,
    required String animationAsset,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 220,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animasi
            SizedBox(
              height: 100,
              child: Lottie.asset(
                animationAsset,
                fit: BoxFit.contain,
              ),
            ),
            
            const SizedBox(height: 15),
            
            // Judul
            Text(
              title,
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.primaryGreen,
              ),
            ),
            
            const SizedBox(height: 5),
            
            // Deskripsi
            Text(
              description,
              style: AppTextStyles.body2.copyWith(
                color: AppColors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}