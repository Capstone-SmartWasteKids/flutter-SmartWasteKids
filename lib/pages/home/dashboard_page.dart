// lib/pages/home/dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/pages/achievement/achievement_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/pages/detect/detect_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/pages/profile/history_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/providers/waste_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';
import 'package:smartwaste/widgets/components/user_profile_header.dart';
import 'package:smartwaste/widgets/components/waste_category_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({Key? key}) : super(key: key);

  Widget _buildQuickAction({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: AppColors.primary),
            const SizedBox(height: 12),
            Text(label, style: AppTextStyles.bodyText2, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          final userProvider = context.read<UserProvider>();
          await userProvider.fetchProfile(context);
          await userProvider.fetchActivities(context);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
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
                    // Tampilkan loading atau placeholder jika data belum ada
                    return const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Aksi Cepat',
                    style: AppTextStyles.headline6,
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      _buildQuickAction(
                        context: context,
                        icon: Icons.camera_alt,
                        label: 'Scan Sampah',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const DetectPage()),
                        ),
                      ),
                      _buildQuickAction(
                        context: context,
                        icon: Icons.history,
                        label: 'Riwayat Saya',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const HistoryPage()),
                        ),
                      ),
                      _buildQuickAction(
                        context: context,
                        icon: Icons.emoji_events,
                        label: 'Pencapaian',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AchievementPage()),
                        ),
                      ),
                      _buildQuickAction(
                        context: context,
                        icon: Icons.category,
                        label: 'Kategori',
                        onTap: () {
                          // Arahkan ke tab Edukasi untuk melihat kategori
                          // atau buat halaman kategori khusus jika perlu
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Fitur kategori akan segera hadir!')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kategori Sampah',
                        style: AppTextStyles.headline6,
                      ),
                      TextButton(
                        onPressed: () {
                          // Arahkan ke halaman kategori lengkap
                        },
                        child: const Text('Lihat Semua'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Daftar kategori sampah (horizontal scroll)
                Consumer<WasteProvider>(
                  builder: (context, wasteProvider, child) {
                    if (wasteProvider.isLoadingCategories) {
                      return const SizedBox(
                        height: 150,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return SizedBox(
                      height: 150,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: wasteProvider.categories.take(5).length,
                        itemBuilder: (context, index) {
                          final category = wasteProvider.categories[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 16.0),
                            child: WasteCategoryCard(
                              name: category.name,
                              imageUrl: category.imageUrl ?? '',
                              itemCount: category.itemCount,
                              onTap: () {
                                // Aksi ketika kartu ditekan, misalnya filter item berdasarkan kategori
                              },
                            ),
                          );
                        },
                      ),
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
}