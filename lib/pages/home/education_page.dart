// lib/pages/home/education_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/pages/education/education_detail_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/providers/education_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class EducationPage extends StatelessWidget {
  const EducationPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edukasi'),
        backgroundColor: AppColors.primary,
      ),
      body: Consumer<EducationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.contents.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(provider.errorMessage!),
              ),
            );
          }

          if (provider.contents.isEmpty) {
            return const Center(child: Text('Belum ada konten edukasi.'));
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchContents(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.contents.length,
              itemBuilder: (context, index) {
                final content = provider.contents[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 3,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Icon(Icons.menu_book, color: AppColors.primary),
                    title: Text(
                      content.title,
                      style: AppTextStyles.headline6.copyWith(fontSize: 16),
                    ),
                    subtitle: Text(
                      content.category,
                      style: AppTextStyles.bodyText2,
                    ),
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
            ),
          );
        },
      ),
    );
  }
}