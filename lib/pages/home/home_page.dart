// lib/pages/home/home_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/pages/home/dashboard_page.dart';
import 'package:smartwaste/pages/home/leaderboard_page.dart';
import 'package:smartwaste/pages/home/education_page.dart';
import 'package:smartwaste/pages/home/profile_page.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/providers/education_provider.dart';
import 'package:smartwaste/providers/leaderboard_provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  // Daftar halaman untuk setiap tab
  final List<Widget> _pages = [
    const DashboardPage(),
    const LeaderboardPage(),
    const EducationPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    // Ambil data awal saat halaman home pertama kali dibuka
    // addPostFrameCallback memastikan context sudah siap sebelum mengakses provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchInitialData();
    });
  }

  void _fetchInitialData() {
    // Menggunakan context.read karena kita hanya ingin memicu aksi, tidak perlu rebuild
    final userProvider = context.read<UserProvider>();
    final leaderboardProvider = context.read<LeaderboardProvider>();
    final achievementProvider = context.read<AchievementProvider>();
    final educationProvider = context.read<EducationProvider>();

    // Ambil data profil dan aktivitas user
    userProvider.fetchProfile(context);
    userProvider.fetchActivities(context);
    
    // Ambil data papan peringkat dan level user
    leaderboardProvider.fetchLeaderboard(context);
    leaderboardProvider.fetchUserLevel(context);
    
    // Ambil data pencapaian dan edukasi
    achievementProvider.fetchAllAchievements();
    educationProvider.fetchContents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga state setiap halaman agar tidak di-reset saat berganti tab
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard_outlined),
            activeIcon: Icon(Icons.leaderboard),
            label: 'Peringkat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: 'Edukasi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}