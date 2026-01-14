// lib/pages/education/education_detail_page.dart

import 'package:flutter/material.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/theme/app_theme.dart';
// Jika konten adalah HTML, Anda perlu menambahkan flutter_html ke pubspec.yaml
// import 'package:flutter_html/flutter_html.dart';

class EducationDetailPage extends StatelessWidget {
  final EducationContent content;

  const EducationDetailPage({Key? key, required this.content}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(content.title),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (content.imageUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(content.imageUrl!),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              content.title,
              style: AppTextStyles.headline1.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 8),
            Text(
              'Kategori: ${content.category}',
              style: AppTextStyles.bodyText2,
            ),
            const Divider(height: 32),
            // Jika konten adalah teks biasa
            Text(content.content, style: AppTextStyles.bodyText1),

            // Jika konten adalah HTML, gunakan widget ini dan uncomment import di atas
            // Html(
            //   data: content.content,
            //   style: {
            //     "body": Style(fontSize: FontSize(16.0)),
            //     "h1": Style(fontSize: FontSize(24.0)),
            //   },
            // ),
          ],
        ),
      ),
    );
  }
}