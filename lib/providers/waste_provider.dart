// lib/providers/waste_provider.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/service/api.dart';

import 'package:smartwaste/providers/auth_provider.dart';

class WasteProvider with ChangeNotifier {
  List<WasteCategory> _categories = [];
  List<WasteItem> _items = [];
  bool _isLoadingCategories = false;
  bool _isLoadingItems = false;
  String? _errorMessage;

  // Getters
  List<WasteCategory> get categories => _categories;
  List<WasteItem> get items => _items;
  bool get isLoadingCategories => _isLoadingCategories;
  bool get isLoadingItems => _isLoadingItems;
  String? get errorMessage => _errorMessage;

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> fetchCategories() async {
    _isLoadingCategories = true;
    notifyListeners();

    try {
      final response = await Api.wasteService.getCategories();
      if (response['success']) {
        _categories = (response['data'] as List)
            .map((json) => WasteCategory.fromJson(json))
            .toList();
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat kategori: $e');
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  Future<void> fetchItems({String? categoryId}) async {
    _isLoadingItems = true;
    notifyListeners();

    try {
      final response = await Api.wasteService.getItems(categoryId: categoryId);
      if (response['success']) {
        _items = (response['data'] as List)
            .map((json) => WasteItem.fromJson(json))
            .toList();
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat item sampah: $e');
    } finally {
      _isLoadingItems = false;
      notifyListeners();
    }
  }

  Future<void> logActivity(BuildContext context, {required int wasteId}) async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) return;

    try {
      await Api.wasteService.logActivity(token: token, wasteId: wasteId);
      // Bisa tambahkan logika untuk refresh user points di AuthProvider/UserProvider
    } catch (e) {
      _setError('Gagal mencatat aktivitas: $e');
    }
  }
}
