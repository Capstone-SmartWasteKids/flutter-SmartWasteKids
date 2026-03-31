import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/education_model.dart';
import 'package:smartwaste/pages/education/education_detail_page.dart';
import 'package:smartwaste/providers/education_provider.dart';

/// Halaman yang menampilkan daftar semua konten edukasi tentang sampah.
/// Pengguna dapat mengetuk setiap item untuk melihat detail lengkapnya.
class EducationPage extends StatefulWidget {
  const EducationPage({super.key});

  @override
  State<EducationPage> createState() => _EducationPageState();
}

class _EducationPageState extends State<EducationPage> {
  @override
  void initState() {
    super.initState();
    // Memuat data konten edukasi saat halaman pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EducationProvider>(context, listen: false).fetchContents();
    });
  }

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
                // Header
                Text(
                  "Edukasi Sampah",
                  style: AppTextStyles.heading1.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  "Pelajari lebih lanjut tentang cara mengelola sampah dengan baik.",
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 30),

                // Daftar Konten
                Consumer<EducationProvider>(
                  builder: (context, provider, child) {
                    // 1. State: Loading
                    if (provider.isLoading) {
                      return const Center(
                        heightFactor: 10,
                        child: CircularProgressIndicator(color: AppColors.white),
                      );
                    }

                    // 2. State: Data Kosong
                    if (provider.contents.isEmpty) {
                      return Center(
                        heightFactor: 8,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Lottie.asset(
                              'assets/animations/empty-box.json',
                              width: 200,
                              repeat: false,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              "Belum Ada Konten",
                              style: AppTextStyles.heading3.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Konten edukasi akan segera tersedia.",
                              style: AppTextStyles.body2.copyWith(
                                color: AppColors.white.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // 3. State: Ada Data
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.contents.length,
                      itemBuilder: (context, index) {
                        final content = provider.contents[index];
                        return _buildEducationCard(content);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Membangun kartu untuk setiap item edukasi.
  Widget _buildEducationCard(EducationContent content) {
    return GestureDetector(
      onTap: () {
        // Navigasi ke halaman detail saat kartu ditekan
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EducationDetailPage(content: content),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16.0),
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
            // Gambar Konten
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0),
                color: AppColors.grey.withValues(alpha: 0.2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: content.gambar != null
                    ? Image.network(
                        content.gambar!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          // Tampilkan ikon default jika gambar gagal dimuat
                          return Icon(
                            Icons.image_not_supported,
                            color: AppColors.grey,
                            size: 40,
                          );
                        },
                      )
                    : Icon(
                        Icons.school,
                        color: AppColors.grey,
                        size: 40,
                      ),
              ),
            ),
            const SizedBox(width: 16.0),

            // Informasi Konten
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    content.judulEdukasi,
                    style: AppTextStyles.heading3.copyWith(
                      color: AppColors.primaryGreen,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    content.deskripsiEdukasi ?? '',
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.grey,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.grey,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}