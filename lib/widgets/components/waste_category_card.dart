// lib/widgets/components/waste_category_card.dart

import 'package:flutter/material.dart';
import 'package:smartwaste/theme/app_theme.dart';

class WasteCategoryCard extends StatelessWidget {
  final String name;
  final String imageUrl;
  final int itemCount;
  final VoidCallback onTap;

  const WasteCategoryCard({
    Key? key,
    required this.name,
    required this.imageUrl,
    required this.itemCount,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image placeholder
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Icon(
                Icons.delete_outline,
                size: 50,
                color: AppColors.primary,
              ),
              // TODO: Ganti dengan Image.network(imageUrl) jika ada URL gambar
              // child: ClipRRect(
              //   borderRadius: const BorderRadius.only(
              //     topLeft: Radius.circular(16),
              //     topRight: Radius.circular(16),
              //   ),
              //   child: Image.network(
              //     imageUrl,
              //     fit: BoxFit.cover,
              //     errorBuilder: (context, error, stackTrace) {
              //       return Icon(Icons.broken_image, color: Colors.grey);
              //     },
              //   ),
              // ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.headline6.copyWith(fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$itemCount item',
                    style: AppTextStyles.bodyText2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}