// lib/widgets/components/user_profile_header.dart

import 'package:flutter/material.dart';

class UserProfileHeader extends StatelessWidget {
  final String username;
  final String email;
  final String? profileImageUrl;
  final int userPoints;
  final int userLevel;

  const UserProfileHeader({
    super.key, // 1. Gunakan super.key
    required this.username,
    required this.email,
    this.profileImageUrl,
    required this.userPoints,
    required this.userLevel,
  });

  @override
  Widget build(BuildContext context) {
    // 2. Ambil tema untuk konsistensi warna
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(
          20, 20, 20, 30), // Tambahkan padding bawah lebih banyak
      decoration: BoxDecoration(
        color: colorScheme.primary,
        // 3. Tambahkan bayangan untuk efek kedalaman
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          // 4. Perbaikan Profile Picture dengan FadeInImage
          _buildProfilePicture(colorScheme),
          const SizedBox(width: 20),
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  // 5. Gunakan gaya teks dari tema
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimary.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildInfoChip('Level $userLevel', colorScheme, theme),
                    const SizedBox(width: 8),
                    _buildInfoChip('$userPoints Poin', colorScheme, theme),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Widget untuk membangun foto profil dengan penanganan loading dan error
  Widget _buildProfilePicture(ColorScheme colorScheme) {
    return CircleAvatar(
      radius: 40,
      backgroundColor: colorScheme.surface,
      child: ClipOval(
        child: profileImageUrl != null && profileImageUrl!.isNotEmpty
            ? FadeInImage(
                placeholder:
                    const AssetImage('assets/images/default_profile.png'),
                image: NetworkImage(profileImageUrl!),
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                // Jika gambar gagal dimuat, tampilkan ikon default
                imageErrorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.person,
                    size: 40,
                    color: colorScheme.primary,
                  );
                },
              )
            : Image.asset(
                'assets/images/default_profile.png',
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
      ),
    );
  }

  /// Widget untuk membangun chip informasi dengan gaya yang lebih baik
  Widget _buildInfoChip(String text, ColorScheme colorScheme, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        // 6. Gunakan warna yang kontras dan menarik
        color: colorScheme.secondary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSecondary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
