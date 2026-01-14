import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/pages/home/dashboard_page.dart';
import 'package:smartwaste/pages/home/leaderboard_page.dart';
import 'package:smartwaste/pages/home/education_page.dart';
import 'package:smartwaste/pages/home/profile_page.dart';
import 'package:smartwaste/pages/chatbot/chatbot_page.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/providers/education_provider.dart';
import 'package:smartwaste/providers/leaderboard_provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardPage(),
    const LeaderboardPage(),
    const EducationPage(),
    const ProfilePage(),
    const ChatbotPage(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchInitialData();
    });
  }

  void _fetchInitialData() {
    final userProvider = context.read<UserProvider>();
    final leaderboardProvider = context.read<LeaderboardProvider>();
    final achievementProvider = context.read<AchievementProvider>();
    final educationProvider = context.read<EducationProvider>();

    userProvider.fetchProfile(context);
    userProvider.fetchActivities(context);
    leaderboardProvider.fetchLeaderboard(context);
    leaderboardProvider.fetchUserLevel(context);
    achievementProvider.fetchAllAchievements();
    educationProvider.fetchContents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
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
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: _pages,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  currentIndex: _currentIndex,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  selectedItemColor: Colors.white,
                  unselectedItemColor: Colors.white.withValues(alpha: 0.6),
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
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
                      icon: Icon(Icons.person_outlined),
                      activeIcon: Icon(Icons.person),
                      label: 'Profil',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.chat_outlined),
                      activeIcon: Icon(Icons.chat),
                      label: 'Chatbot',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
