// lib/providers/user_provider.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/service/api.dart';

import 'package:smartwaste/providers/auth_provider.dart';

class UserProvider with ChangeNotifier {
  User? _profile;
  List<UserActivity> _activities = [];
  bool _isLoadingProfile = false;
  bool _isLoadingActivities = false;
  String? _errorMessage;

  // Getters
  User? get profile => _profile;
  List<UserActivity> get activities => _activities;
  bool get isLoadingProfile => _isLoadingProfile;
  bool get isLoadingActivities => _isLoadingActivities;
  String? get errorMessage => _errorMessage;

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> fetchProfile(BuildContext context) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    _isLoadingProfile = true;
    notifyListeners();

    try {
      final response = await Api.userService.getProfile(token: token);
      if (response['success']) {
        _profile = User.fromJson(response['data']);
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat profil: $e');
    } finally {
      _isLoadingProfile = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(BuildContext context,
      {required Map<String, dynamic> userData}) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    _setError(null);
    try {
      final response =
          await Api.userService.updateProfile(token: token, userData: userData);
      if (response['success']) {
        // Refresh data profil setelah update
        await fetchProfile(context);
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memperbarui profil: $e');
    }
  }

  Future<void> fetchActivities(BuildContext context) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    _isLoadingActivities = true;
    notifyListeners();

    try {
      final response = await Api.userService.getActivities(token: token);
      if (response['success']) {
        _activities = (response['data'] as List)
            .map((json) => UserActivity.fromJson(json))
            .toList();
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat aktivitas: $e');
    } finally {
      _isLoadingActivities = false;
      notifyListeners();
    }
  }
}
