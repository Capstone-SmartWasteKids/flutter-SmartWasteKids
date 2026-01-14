// lib/providers/providers.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/providers/chatbot_provider.dart';
import 'package:smartwaste/providers/education_provider.dart';
import 'package:smartwaste/providers/leaderboard_provider.dart';
import 'package:smartwaste/providers/prediction_provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/providers/waste_provider.dart';

/// Widget yang membungkus semua aplikasi dengan provider yang diperlukan.
class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // AuthProvider harus berada di paling atas karena provider lain mungkin memerlukannya
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => WasteProvider()),
        ChangeNotifierProvider(create: (_) => AchievementProvider()),
        ChangeNotifierProvider(create: (_) => EducationProvider()),
        ChangeNotifierProvider(create: (_) => LeaderboardProvider()),
        ChangeNotifierProvider(create: (_) => PredictionProvider()),
        ChangeNotifierProvider(create: (_) => ChatbotProvider()),
      ],
      child: child,
    );
  }
}
