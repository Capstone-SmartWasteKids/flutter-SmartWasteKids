import 'package:flutter/material.dart';
import 'pages/auth/login.dart';
import 'pages/home/homepage.dart';
import 'pages/achivement/achievement_page.dart';
import 'pages/profile/profile_page.dart';
import 'pages/detect/camera.dart';

void main() {
  runApp(const SmartWasteKidsApp());
}

class SmartWasteKidsApp extends StatelessWidget {
  const SmartWasteKidsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartWasteKids',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.lightBlue[50],
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const LoginPage(),
      routes: {
        '/login': (_) => const LoginPage(),
        '/homepage': (_) => const Homepage(),
        '/achievement': (_) => const AchievementPage(),
        '/profile': (_) => const ProfilePage(),
        '/detect': (_) => const CameraPage(),
      },
    );
  }
}
