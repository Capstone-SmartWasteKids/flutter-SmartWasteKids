import 'package:flutter/material.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/education_model.dart';

/// Halaman detail untuk menampilkan informasi lengkap dari satu konten edukasi.
class EducationDetailPage extends StatelessWidget {
  final EducationContent content;

  const EducationDetailPage({
    super.key,
    required this.content,
  });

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header dengan tombol kembali
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "Detail Edukasi",
                      style: AppTextStyles.heading2.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Konten Utama
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Gambar
                      if (content.gambar != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: Image.network(
                            content.gambar!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 200,
                                color: AppColors.grey.withValues(alpha: 0.2),
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    color: AppColors.grey,
                                    size: 50,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 20.0),

                      // Judul
                      Text(
                        content.judulEdukasi,
                        style: AppTextStyles.heading2.copyWith(
                          color: AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 16.0),

                      // Deskripsi
                      Text(
                        content.deskripsiEdukasi ?? 'Tidak ada deskripsi.',
                        style: AppTextStyles.body1.copyWith(
                          color: Colors.black87,
                          height: 1.6, // Spasi antar baris
                        ),
                      ),
                      const SizedBox(height: 30.0),

                      // Footer (Opsional)
                      Center(
                        child: Text(
                          "Mari jaga bumi kita bersama-sama! 🌍",
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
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
}