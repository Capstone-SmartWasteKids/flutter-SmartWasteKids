// lib/pages/home/profile_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/pages/auth/login_page.dart';
import 'package:smartwaste/pages/achievement/achievement_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/pages/profile/edit_profile_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/pages/profile/history_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';
import 'package:smartwaste/widgets/components/user_profile_header.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({Key? key}) : super(key: key);

  Widget _buildMenuOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      // ignore: use_build_context_synchronously
      await context.read<AuthProvider>().logout();
      // ignore: use_build_context_synchronously
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Consumer untuk mendapatkan data user dan menampilkan header
            Consumer<UserProvider>(
              builder: (context, userProvider, child) {
                if (userProvider.profile != null) {
                  return UserProfileHeader(
                    username: userProvider.profile!.displayName,
                    email: userProvider.profile!.email,
                    profileImageUrl: userProvider.profile!.profileImageUrl,
                    userPoints: userProvider.profile!.points,
                    userLevel: userProvider.profile!.levelId,
                  );
                }
                return const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildMenuOption(
              context: context,
              icon: Icons.edit,
              title: 'Edit Profil',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EditProfilePage()),
                );
              },
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.emoji_events,
              title: 'Pencapaian Saya',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AchievementPage()),
                );
              },
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.history,
              title: 'Riwayat Aktivitas',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HistoryPage()),
                );
              },
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.info_outline,
              title: 'Tentang Aplikasi',
              onTap: () {
                // TODO: Navigasi ke halaman tentang
                showAboutDialog(
                  context: context,
                  applicationName: 'SmartWaste Kids',
                  applicationVersion: '1.0.0',
                  applicationIcon: const Icon(Icons.recycling, size: 48),
                );
              },
            ),
            const Divider(),
            _buildMenuOption(
              context: context,
              icon: Icons.logout,
              title: 'Keluar',
              onTap: () => _showLogoutDialog(context),
            ),
          ],
        ),
      ),
    );
  }
}