import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/models/waste_category_model.dart';
import 'package:smartwaste/models/waste_item_model.dart';
import 'auth_provider.dart';

class WasteProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // --- State ---
  List<WasteCategory> _categories = [];
  List<WasteItem> _items = [];
  Map<String, dynamic>? _predictionResult;
  bool _isLoading = false;
  String _errorMessage = '';

  // --- Getters ---
  List<WasteCategory> get categories => _categories;
  List<WasteItem> get items => _items;
  Map<String, dynamic>? get predictionResult => _predictionResult;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // =========================================================
  // KATEGORI SAMPAH
  // =========================================================

  /// Mengambil semua kategori sampah dari server (PUBLIC API).
  Future<void> fetchCategories() async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      final response = await _apiService.getWasteCategories();

      if (response['success']) {
        _categories = (response['data'] as List)
            .map((json) => WasteCategory.fromJson(json))
            .toList();
      } else {
        _errorMessage =
            response['message'] ?? 'Gagal mengambil kategori sampah';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoadingState(false);
    }
  }

  // =========================================================
  // ITEM SAMPAH
  // =========================================================

  /// Mengambil item sampah, bisa difilter berdasarkan kategori (PUBLIC API).
  Future<void> fetchItems({String? categoryId}) async {
    _setLoadingState(true);
    _errorMessage = '';

    try {
      final response = await _apiService.getWasteItems(categoryId: categoryId);

      if (response['success']) {
        _items = (response['data'] as List)
            .map((json) => WasteItem.fromJson(json))
            .toList();
      } else {
        _errorMessage = response['message'] ?? 'Gagal mengambil item sampah';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoadingState(false);
    }
  }

  // =========================================================
  // PREDICT WASTE (ML / PRIVATE API)
  // =========================================================

  /// Mengirim gambar ke server untuk diprediksi jenis sampahnya.
  /// WAJIB login (menggunakan token JWT).
  Future<bool> predictWaste({
    required BuildContext context,
    required File imageFile,
  }) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) {
      _errorMessage = 'User belum login';
      return false;
    }

    _setLoadingState(true);
    _errorMessage = '';
    _predictionResult = null;

    try {
      final token = authProvider.token;
      if (token == null) {
        _errorMessage = 'Token tidak ditemukan';
        return false;
      }

      final response = await _apiService.predictWaste(
        imageFile: imageFile,
        token: token,
      );

      if (response['success']) {
        _predictionResult = response['data'];
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Prediksi sampah gagal';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  // =========================================================
  // UTIL
  // =========================================================

  void clearPrediction() {
    _predictionResult = null;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage.isNotEmpty) {
      _errorMessage = '';
      notifyListeners();
    }
  }

  void _setLoadingState(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }
}
