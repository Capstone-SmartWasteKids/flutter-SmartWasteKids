// lib/pages/home/dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/pages/achievement/achievement_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/pages/detect/detect_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/pages/profile/history_page.dart'; // Asumsi halaman ini ada
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/providers/waste_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';
// import 'package:smartwaste/widgets/components/user_profile_header.dart'; // Tidak akan digunakan langsung
// import 'package:smartwaste/widgets/components/waste_category_card.dart'; // Tidak akan digunakan langsung

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  // Hanya UI yang diubah, logika onTap tetap sama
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
          // UI: Ubah warna kartu
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // UI: Ubah warna ikon
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              label,
              // UI: Ubah warna teks
              style: AppTextStyles.bodyText2.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Widget helper untuk membuat kartu kategori dengan UI baru
  Widget _buildWasteCategoryCard({
    required String name,
    required String imageUrl,
    required int itemCount,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap, // Logika tetap sama
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // UI: Ubah warna kartu
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Placeholder untuk gambar kategori
            Container(
              height: 70,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.category,
                color: Colors.white,
                size: 30,
              ),
              alignment: Alignment.center,
            ),
            const SizedBox(height: 8),
            Text(
              name,
              // UI: Ubah warna teks
              style: AppTextStyles.bodyText2.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '$itemCount item',
              // UI: Ubah warna teks
              style: AppTextStyles.caption.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // LOGIKA: Scaffold dan RefreshIndicator dipertahankan
    return Scaffold(
      // UI: Tambahkan background gradien menggunakan Stack
      body: Stack(
        children: [
          // Latar belakang gradien
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0D3D0D),
                  Color(0xFF1A5C1A),
                  Color(0xFF2E7D32),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Konten asli di atas gradien
          RefreshIndicator(
            onRefresh: () async {
              // LOGIKA: Pemanggilan provider tetap sama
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
                    // LOGIKA: Consumer untuk data user dipertahankan
                    Consumer<UserProvider>(
                      builder: (context, userProvider, child) {
                        if (userProvider.profile != null) {
                          // UI: Ganti UserProfileHeader dengan kartu kustom bertema hijau tua
                          return Container(
                            margin: const EdgeInsets.all(16.0),
                            padding: const EdgeInsets.all(20.0),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.3),
                                      backgroundImage: userProvider
                                                  .profile!.profileImageUrl !=
                                              null
                                          ? NetworkImage(userProvider
                                              .profile!.profileImageUrl!)
                                          : null,
                                      child: userProvider
                                                  .profile!.profileImageUrl ==
                                              null
                                          ? const Icon(Icons.person,
                                              size: 30, color: Colors.white)
                                          : null,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            userProvider.profile!.displayName,
                                            // UI: Ubah warna teks
                                            style: AppTextStyles.headline6
                                                .copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            userProvider.profile!.email,
                                            // UI: Ubah warna teks
                                            style: AppTextStyles.bodyText2
                                                .copyWith(
                                              color: Colors.white
                                                  .withValues(alpha: 0.8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    Column(
                                      children: [
                                        Text(
                                          '${userProvider.profile!.points}',
                                          // UI: Ubah warna teks
                                          style:
                                              AppTextStyles.headline6.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Poin',
                                          // UI: Ubah warna teks
                                          style: AppTextStyles.caption.copyWith(
                                            color: Colors.white
                                                .withValues(alpha: 0.8),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      width: 1,
                                      height: 40,
                                      // UI: Ubah warna pembatas
                                      color:
                                          Colors.white.withValues(alpha: 0.3),
                                    ),
                                    Column(
                                      children: [
                                        Text(
                                          'Level ${userProvider.profile!.levelId}',
                                          // UI: Ubah warna teks
                                          style:
                                              AppTextStyles.headline6.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Level Saat Ini',
                                          // UI: Ubah warna teks
                                          style: AppTextStyles.caption.copyWith(
                                            color: Colors.white
                                                .withValues(alpha: 0.8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }
                        // LOGIKA: Loading indicator tetap sama, hanya warna yang diubah
                        return const SizedBox(
                          height: 200,
                          child: Center(
                              child: CircularProgressIndicator(
                            color: Colors.white,
                          )),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'Aksi Cepat',
                        // UI: Ubah warna teks
                        style: AppTextStyles.headline6.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: GridView.count(
                        // LOGIKA: Konfigurasi GridView tetap sama
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.2,
                        // LOGIKA: Data dan onTap tetap sama
                        children: [
                          _buildQuickAction(
                            context: context,
                            icon: Icons.camera_alt,
                            label: 'Scan Sampah',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const DetectPage()),
                            ),
                          ),
                          _buildQuickAction(
                            context: context,
                            icon: Icons.history,
                            label: 'Riwayat Saya',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const HistoryPage()),
                            ),
                          ),
                          _buildQuickAction(
                            context: context,
                            icon: Icons.emoji_events,
                            label: 'Pencapaian',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const AchievementPage()),
                            ),
                          ),
                          _buildQuickAction(
                            context: context,
                            icon: Icons.category,
                            label: 'Kategori',
                            onTap: () {
                              // LOGIKA: SnackBar tetap sama, hanya UI yang diubah
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                      'Fitur kategori akan segera hadir!'),
                                  backgroundColor: AppColors.primary,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                  ),
                                ),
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
                            // UI: Ubah warna teks
                            style: AppTextStyles.headline6.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              // Logika tetap sama
                            },
                            child: Text(
                              'Lihat Semua',
                              // UI: Ubah warna teks
                              style: AppTextStyles.bodyText2.copyWith(
                                color: Colors.white,
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // LOGIKA: Consumer untuk WasteCategory tetap sama
                    Consumer<WasteProvider>(
                      builder: (context, wasteProvider, child) {
                        if (wasteProvider.isLoadingCategories) {
                          // LOGIKA: Loading tetap sama, warna diubah
                          return const SizedBox(
                            height: 150,
                            child: Center(
                                child: CircularProgressIndicator(
                              color: Colors.white,
                            )),
                          );
                        }
                        return SizedBox(
                          height: 150,
                          child: ListView.builder(
                            // LOGIKA: Konfigurasi ListView tetap sama
                            scrollDirection: Axis.horizontal,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            itemCount: wasteProvider.categories.take(5).length,
                            itemBuilder: (context, index) {
                              final category = wasteProvider.categories[index];
                              // LOGIKA: Data dan onTap tetap sama, hanya UI kartu yang diganti
                              return Padding(
                                padding: const EdgeInsets.only(right: 16.0),
                                child: _buildWasteCategoryCard(
                                  name: category.name,
                                  imageUrl: category.imageUrl ?? '',
                                  itemCount: category.itemCount,
                                  onTap: () {
                                    // Logika tetap sama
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
        ],
      ),
    );
  }
}
