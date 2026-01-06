import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/app.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/providers/achievement_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AchievementProvider()),
      ],
      child: const App(),
    ),
  );
}