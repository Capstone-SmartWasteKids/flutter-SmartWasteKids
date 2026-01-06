import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/profile/profile_edit_page.dart';
import 'package:smartwaste/pages/auth/login_page.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    // Load user activities when the page is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).getUserActivities();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final userProvider = Provider.of<UserProvider>(context);
    final userActivities = userProvider.userActivities;
    
    // Calculate statistics
    final totalActivities = userActivities.length;
    final correctActivities = userActivities.where((activity) => activity.isCorrect).length;
    final accuracy = totalActivities > 0 ? (correctActivities / totalActivities * 100).round() : 0;
    final totalPoints = userActivities.fold(0, (sum, activity) => sum + activity.pointsEarned);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    Text(
                      "Profil Saya",
                      style: AppTextStyles.heading2.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ProfileEditPage()),
                        );
                      },
                      icon: const Icon(
                        Icons.edit,
                        color: AppColors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 30),
                
                // Profile Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Avatar
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person,
                          color: AppColors.primaryGreen,
                          size: 50,
                        ),
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // Name
                      Text(
                        user?.namaLengkap ?? "User",
                        style: AppTextStyles.heading2,
                      ),
                      
                      const SizedBox(height: 5),
                      
                      // Email
                      Text(
                        user?.email ?? "",
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.grey,
                        ),
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // Level and Points
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatCard(
                            title: "Level",
                            value: user?.level ?? "Pemula",
                            icon: Icons.star,
                          ),
                          _buildStatCard(
                            title: "Poin",
                            value: "${user?.currentPoints ?? 0}",
                            icon: Icons.emoji_events,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Statistics Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Statistik",
                        style: AppTextStyles.heading3,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Stats
                      _buildStatRow(
                        title: "Total Deteksi",
                        value: "$totalActivities",
                        icon: Icons.camera_alt,
                        color: AppColors.primaryGreen,
                      ),
                      
                      const SizedBox(height: 15),
                      
                      _buildStatRow(
                        title: "Deteksi Benar",
                        value: "$correctActivities",
                        icon: Icons.check_circle,
                        color: AppColors.success,
                      ),
                      
                      const SizedBox(height: 15),
                      
                      _buildStatRow(
                        title: "Akurasi",
                        value: "$accuracy%",
                        icon: Icons.pie_chart,
                        color: accuracy >= 70 ? AppColors.success : AppColors.warning,
                      ),
                      
                      const SizedBox(height: 15),
                      
                      _buildStatRow(
                        title: "Total Poin",
                        value: "$totalPoints",
                        icon: Icons.star,
                        color: AppColors.accentYellow,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Recent Activities
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "Aktivitas Terkini",
                            style: AppTextStyles.heading3,
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              // TODO: Navigate to all activities
                            },
                            child: Text(
                              "Lihat Semua",
                              style: AppTextStyles.body2.copyWith(
                                color: AppColors.primaryGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 15),
                      
                      userActivities.isEmpty
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.history,
                                    color: AppColors.grey,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Belum ada aktivitas",
                                    style: AppTextStyles.body2.copyWith(
                                      color: AppColors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: userActivities.take(3).map((activity) {
                                return _buildActivityItem(activity);
                              }).toList(),
                            ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Logout Button
                CustomButton(
                  text: "Keluar",
                  onPressed: () {
                    _showLogoutDialog();
                  },
                  backgroundColor: AppColors.error,
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.primaryGreen,
            size: 30,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.primaryGreen,
            ),
          ),
          Text(
            title,
            style: AppTextStyles.body2.copyWith(
              color: AppColors.primaryGreen.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.body2,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.body2.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: activity.isCorrect ? AppColors.success : AppColors.error,
              shape: BoxShape.circle,
            ),
            child: Icon(
              activity.isCorrect ? Icons.check : Icons.close,
              color: AppColors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.wasteName ?? "Sampah tidak diketahui",
                  style: AppTextStyles.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "${activity.binType ?? "Tempat sampah"} - ${activity.pointsEarned} poin",
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatDate(activity.createdAt),
            style: AppTextStyles.body2.copyWith(
              color: AppColors.grey,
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

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          "Keluar",
          style: AppTextStyles.heading3,
        ),
        content: Text(
          "Apakah Anda yakin ingin keluar dari akun?",
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Batal",
              style: AppTextStyles.body2.copyWith(
                color: AppColors.grey,
              ),
            ),
          ),
          CustomButton(
            text: "Keluar",
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            backgroundColor: AppColors.error,
            width: 100,
            height: 40,
          ),
        ],
      ),
    );
  }
}