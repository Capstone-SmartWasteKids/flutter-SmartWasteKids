import 'package:flutter/material.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/education_model.dart';

class EducationDetailPage extends StatelessWidget {
  final EducationContent content;

  const EducationDetailPage({
    super.key,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppColors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Edukasi Sampah",
          style: AppTextStyles.heading3.copyWith(
            color: AppColors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.share,
              color: AppColors.white,
            ),
            onPressed: () {
              // Implement share functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Fitur berbagi akan segera hadir!'),
                  backgroundColor: AppColors.accentYellow,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image
            if (content.imageUrl != null)
              Container(
                width: double.infinity,
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: AppColors.white.withValues(alpha: 0.2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    content.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Icon(
                          Icons.image_not_supported,
                          color: AppColors.white.withValues(alpha: 0.7),
                          size: 50,
                        ),
                      );
                    },
                  ),
                ),
              ),
            
            const SizedBox(height: 20),
            
            // Category badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: BoxDecoration(
                color: _getCategoryColor(content.category),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                content.category,
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            const SizedBox(height: 15),
            
            // Title
            Text(
              content.title,
              style: AppTextStyles.heading2.copyWith(
                color: AppColors.white,
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Content
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                content.content,
                style: AppTextStyles.body1.copyWith(
                  color: AppColors.white,
                  height: 1.5,
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Fun fact section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.accentYellow.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.accentYellow,
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb,
                        color: AppColors.accentYellow,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Tahukah Kamu?",
                        style: AppTextStyles.heading3.copyWith(
                          color: AppColors.accentYellow,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _getFunFact(content.category),
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.favorite_border,
                        color: AppColors.white,
                      ),
                      onPressed: () {
                        // Implement like functionality
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Konten disukai!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.bookmark_border,
                        color: AppColors.white,
                      ),
                      onPressed: () {
                        // Implement bookmark functionality
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Konten disimpan!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'organik':
        return AppColors.success;
      case 'anorganik':
        // Menggunakan warna yang sudah ada di AppColors sebagai pengganti 'info'
        return AppColors.primaryGreen; // atau gunakan warna lain yang sesuai
      case 'b3':
        return AppColors.error;
      case 'daur ulang':
        return AppColors.accentYellow;
      default:
        return AppColors.primaryGreen;
    }
  }

  String _getFunFact(String category) {
    switch (category.toLowerCase()) {
      case 'organik':
        return "Sampah organik dapat diurai menjadi kompos yang berguna untuk menyuburkan tanaman dalam waktu 2-6 bulan!";
      case 'anorganik':
        return "Sampah anorganik seperti plastik membutuhkan waktu hingga 500 tahun untuk terurai secara alami di lingkungan!";
      case 'b3':
        return "Bahan Berbahaya dan Beracun (B3) seperti baterai mengandung logam berat yang dapat mencemari tanah dan air jika dibuang sembarangan!";
      case 'daur ulang':
        return "Dengan mendaur ulang 1 ton kertas, kita dapat menyimpan 17 pohon, 7.000 galon air, dan cukup energi untuk menyalakan listrik sebuah rumah selama 6 bulan!";
      default:
        return "Setiap tahun, manusia menghasilkan lebih dari 2 miliar ton sampah di seluruh dunia. Mari kita mulai mengurangi sampah dari sekarang!";
    }
  }
}