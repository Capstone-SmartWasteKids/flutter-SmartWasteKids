import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/user_activity_model.dart'; // Pastikan ini adalah model yang benar
import 'package:smartwaste/pages/detect/camera_page.dart';
import 'package:smartwaste/pages/achievement/achievement_page.dart';
import 'package:smartwaste/pages/education/education_page.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/providers/activity_provider.dart'; // Ganti UserProvider dengan ActivityProvider
import 'package:smartwaste/widgets/custom_button.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    // Load data when the page is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Gunakan ActivityProvider untuk mengambil aktivitas pengguna
      final userId = Provider.of<AuthProvider>(context, listen: false)
          .user
          ?.idUsers
          .toString();
      if (userId != null) {
        Provider.of<ActivityProvider>(context, listen: false)
            .fetchUserActivities(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final activityProvider = Provider.of<ActivityProvider>(context);
    final userActivities = activityProvider.userActivities;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with user info
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  // Tampilkan foto profil jika ada
                  child: user?.fotoProfile != null
                      ? ClipOval(
                          child: Image.network(
                            user!.fotoProfile!,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              // Jika gagal memuat, tampilkan ikon default
                              return Icon(Icons.person,
                                  color: AppColors.white, size: 30);
                            },
                          ),
                        )
                      : Icon(Icons.person, color: AppColors.white, size: 30),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Halo, ${user?.namaLengkap ?? 'User'}!",
                        style: AppTextStyles.heading2.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      // Gunakan helper method getLevelName() dari model User
                      Text(
                        "Level ${user?.getLevelName() ?? 'Pemula'}",
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                // PERBAIKAN: Sementara hapus tampilan poin karena memerlukan perhitungan dari tabel lain
                // Anda bisa menambahkannya kembali setelah membuat logika perhitungan total poin
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.accentYellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        color: AppColors.primaryGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        "Lv. ${user?.currentLevel ?? 1}", // Tampilkan level numerik
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Welcome animation
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Lottie.asset(
                'assets/animations/waving-hand.json',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 30),

            // Quick Actions
            Text(
              "Aksi Cepat",
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionCard(
                    title: "Deteksi Sampah",
                    icon: Icons.camera_alt,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CameraPage()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildQuickActionCard(
                    title: "Pencapaian",
                    icon: Icons.emoji_events,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AchievementPage()),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            // Education Card (dibuat full width)
            _buildQuickActionCard(
              padding: const EdgeInsets.only(
                  top: 20.0, bottom: 20.0, right: 20.0, left: 20.0),
              title: "Edukasi Sampah",
              icon: Icons.school,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EducationPage()),
                );
              },
            ),
            const SizedBox(height: 30),

            // Recent Activities
            Text(
              "Aktivitas Terkini",
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 15),
            activityProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.white))
                : userActivities.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.history,
                              color: AppColors.white.withValues(alpha: 0.7),
                              size: 40,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Belum ada aktivitas",
                              style: AppTextStyles.body2.copyWith(
                                color: AppColors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Mulai deteksi sampah untuk melihat aktivitas Anda di sini!",
                              style: AppTextStyles.body2.copyWith(
                                color: AppColors.white.withValues(alpha: 0.7),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : Column(
                        // PERBAIKAN: Gunakan UserActivityWithDetails
                        children: userActivities.take(3).map((activity) {
                          return _buildActivityCard(activity);
                        }).toList(),
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    EdgeInsets? padding,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: AppColors.white,
              size: 40,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: AppTextStyles.body2.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // PERBAIKAN: Perbarui untuk menggunakan UserActivityWithDetails
  Widget _buildActivityCard(UserActivityWithDetails activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          // PERBAIKAN: Tampilkan gambar sampah jika ada, jika tidak ikon default
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: activity.gambarSampah != null
                ? ClipOval(
                    child: Image.network(
                      activity.gambarSampah!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.delete,
                            color: AppColors.white, size: 24);
                      },
                    ),
                  )
                : Icon(Icons.delete, color: AppColors.white, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.namaSampah, // PERBAIKAN: Gunakan namaSampah
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  activity.jenisSampah, // PERBAIKAN: Gunakan jenisSampah
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatDate(
                activity.waktuAktivitas), // PERBAIKAN: Gunakan waktuAktivitas
            style: AppTextStyles.body2.copyWith(
              color: AppColors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return "${difference.inDays} hari lalu";
    } else if (difference.inHours > 0) {
      return "${difference.inHours} jam lalu";
    } else if (difference.inMinutes > 0) {
      return "${difference.inMinutes} menit lalu";
    } else {
      return "Baru saja";
    }
  }
}
