// lib/widgets/components/achievement_item.dart

import 'package:flutter/material.dart';

class AchievementItem extends StatelessWidget {
  final String title;
  final String description;
  final String? iconUrl; // Jadikan nullable untuk menangani kasus tanpa ikon
  final bool isUnlocked;

  const AchievementItem({
    super.key, // Gunakan super.key
    required this.title,
    required this.description,
    this.iconUrl,
    this.isUnlocked = false,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Ambil tema dari context untuk konsistensi
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // 2. Tentukan warna dan gaya secara dinamis berdasarkan status
    final borderColor = isUnlocked
        ? colorScheme.primary.withOpacity(0.5)
        : Colors.grey.shade400;
    final iconBackgroundColor = isUnlocked
        ? colorScheme.primary.withOpacity(0.1)
        : Colors.grey.shade400;
    final iconColor = isUnlocked ? colorScheme.primary : Colors.grey.shade600;
    final titleStyle = theme.textTheme.bodyLarge?.copyWith(
      fontWeight: FontWeight.bold,
      color: isUnlocked ? colorScheme.onSurface : Colors.grey.shade700,
    );
    final descriptionStyle = theme.textTheme.bodyMedium?.copyWith(
      color: isUnlocked
          ? colorScheme.onSurface.withOpacity(0.7)
          : Colors.grey.shade600,
    );

    return Opacity(
      opacity: isUnlocked ? 1.0 : 0.6,
      child: Card(
        elevation: isUnlocked ? 4 : 1,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // 3. Ikon Pencapaian (dengan penanganan gambar)
              _buildAchievementIcon(iconBackgroundColor, iconColor),
              const SizedBox(width: 16),
              // 4. Informasi Teks
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: titleStyle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: descriptionStyle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // 5. Ikon Status
              if (isUnlocked)
                Icon(
                  Icons.check_circle,
                  color: colorScheme.primary,
                  size: 28,
                )
              else
                Icon(
                  Icons.lock,
                  color: Colors.grey.shade500,
                  size: 28,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Widget untuk membangun ikon, dengan dukungan untuk gambar dari URL dan fallback
  Widget _buildAchievementIcon(Color iconBackgroundColor, Color iconColor) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: iconBackgroundColor,
        shape: BoxShape.circle,
      ),
      child: ClipRRect(
        // Memastikan gambar juga melingkar
        borderRadius: BorderRadius.circular(30),
        child: iconUrl != null && iconUrl!.isNotEmpty
            ? Image.network(
                iconUrl!,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Jika gambar gagal dimuat, tampilkan ikon default
                  return _buildDefaultIcon(iconColor);
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                    ),
                  );
                },
              )
            : _buildDefaultIcon(
                iconColor), // Jika tidak ada URL, tampilkan ikon default
      ),
    );
  }

  /// Ikon default jika tidak ada gambar atau gambar gagal dimuat
  Widget _buildDefaultIcon(Color iconColor) {
    return Icon(
      isUnlocked ? Icons.emoji_events : Icons.help_outline,
      color: iconColor,
      size: 30,
    );
  }
}
