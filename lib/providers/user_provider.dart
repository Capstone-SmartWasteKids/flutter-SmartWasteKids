import 'package:flutter/material.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/core/storage/storage_service.dart';
import 'package:smartwaste/models/user_activity_model.dart';
import 'package:smartwaste/models/waste_item_model.dart';
import 'package:smartwaste/models/bin_model.dart';

class UserProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<UserActivity> _userActivities = [];
  List<WasteItem> _wasteItems = [];
  List<Bin> _bins = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  // Getters
  List<UserActivity> get userActivities => _userActivities;
  List<WasteItem> get wasteItems => _wasteItems;
  List<Bin> get bins => _bins;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Get user activities
  Future<void> getUserActivities() async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final userData = await StorageService.getUserData();
      final token = await StorageService.getToken();
      
      if (userData['userId'] == null || token == null) {
        _errorMessage = 'User not authenticated';
        notifyListeners();
        return;
      }
      
      final response = await _apiService.getUserActivities(
        userId: userData['userId']!,
        token: token,
      );
      
      if (response['success']) {
        final List<dynamic> activitiesData = response['data'];
        _userActivities = activitiesData
            .map((data) => UserActivity.fromJson(data))
            .toList();
      } else {
        _errorMessage = response['message'] ?? 'Failed to load activities';
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading activities: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Get waste items
  Future<void> getWasteItems() async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _apiService.getWasteItems();
      
      if (response['success']) {
        final List<dynamic> wasteItemsData = response['data'];
        _wasteItems = wasteItemsData
            .map((data) => WasteItem.fromJson(data))
            .toList();
      } else {
        _errorMessage = response['message'] ?? 'Failed to load waste items';
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading waste items: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Get bins
  Future<void> getBins() async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final response = await _apiService.getBins();
      
      if (response['success']) {
        final List<dynamic> binsData = response['data'];
        _bins = binsData.map((data) => Bin.fromJson(data)).toList();
      } else {
        _errorMessage = response['message'] ?? 'Failed to load bins';
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading bins: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  // Log waste detection activity
  Future<bool> logActivity({
    required int wasteId,
    required int binId,
    required bool isCorrect,
    required int pointsEarned,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    
    try {
      final userData = await StorageService.getUserData();
      final token = await StorageService.getToken();
      
      if (userData['userId'] == null || token == null) {
        _errorMessage = 'User not authenticated';
        notifyListeners();
        return false;
      }
      
      final response = await _apiService.logActivity(
        userId: userData['userId']!,
        token: token,
        wasteId: wasteId,
        binId: binId,
        isCorrect: isCorrect,
        pointsEarned: pointsEarned,
      );
      
      if (response['success']) {
        // Refresh user activities
        await getUserActivities();
        _setLoading(false);
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Failed to log activity';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error logging activity: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Get waste item by ID
  WasteItem? getWasteItemById(int wasteId) {
    try {
      return _wasteItems.firstWhere((item) => item.wasteId == wasteId);
    } catch (e) {
      return null;
    }
  }
  
  // Get bin by ID
  Bin? getBinById(int binId) {
    try {
      return _bins.firstWhere((bin) => bin.binId == binId);
    } catch (e) {
      return null;
    }
  }
  
  // Get bin by category
  Bin? getBinByCategory(int categoryId) {
    try {
      return _bins.firstWhere((bin) => bin.acceptedCategoryId == categoryId);
    } catch (e) {
      return null;
    }
  }
  
  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}