import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/home/dashboard_page.dart';
import 'package:smartwaste/pages/detect/detection_choice_page.dart';
import 'package:smartwaste/pages/education/education_page.dart';
import 'package:smartwaste/pages/achievement/achievement_page.dart';
import 'package:smartwaste/pages/profile/profile_page.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';
// Import halaman chatbot
import 'package:smartwaste/pages/chatbot/chatbot_page.dart';

/// Homepage acts as the main shell for the authenticated user experience.
///
/// It hosts a [BottomNavigationBar] to navigate between the core features
/// of the app and a [FloatingActionButton] for quick access to the chatbot.
/// This widget itself does not contain much logic, but rather delegates
/// to the feature-specific pages (Dashboard, Detection, etc.).
class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _currentIndex = 0;

  /// List of core pages accessible via the bottom navigation bar.
  final List<Widget> _pages = [
    const DashboardPage(),
    const DetectionChoicePage(),
    const EducationPage(),
    const AchievementPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    // Retrieve the authenticated user from AuthProvider.
    // The AuthWrapper should prevent this page from being accessed if the user is null,
    // but we add a check for robustness.
    final user = Provider.of<AuthProvider>(context).user;

    // If user data is somehow not available, show a loading indicator.
    // This is a safeguard and should ideally not be hit due to AuthWrapper logic.
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      // The body is a container with a gradient background for visual consistency.
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
          ),
        ),
        // Display the currently selected page from the list.
        child: _pages[_currentIndex],
      ),
      // Custom-styled bottom navigation bar.
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            // Update the state to switch the displayed page.
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.white,
          selectedItemColor: AppColors.primaryGreen,
          unselectedItemColor: AppColors.grey,
          elevation: 0, // Elevation is handled by the Container's boxShadow
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: AppStrings.home,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.camera_alt),
              label: AppStrings.detect,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.school),
              label: "Edukasi",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.emoji_events),
              label: AppStrings.achievement,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: AppStrings.profile,
            ),
          ],
        ),
      ),
      // Floating action button for quick access to the chatbot feature.
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to the ChatbotPage when the button is pressed.
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatbotPage()),
          );
        },
        backgroundColor: AppColors.primaryGreen,
        child: const Icon(Icons.chat, color: Colors.white),
        tooltip: 'Chat dengan Eco-Bot',
      ),
      // Position the floating action button at the end (bottom-right).
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}