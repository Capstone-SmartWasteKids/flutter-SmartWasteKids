import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/models/waste_category_model.dart';
import 'package:smartwaste/models/waste_item_model.dart';

class WasteProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<WasteCategory> _categories = [];
  List<WasteItem> _items = [];
  Map<String, dynamic>? _predictionResult;
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  List<WasteCategory> get categories => _categories;
  List<WasteItem> get items => _items;
  Map<String, dynamic>? get predictionResult => _predictionResult;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  /// Mengambil semua kategori sampah dari server.
  Future<void> fetchCategories() async {
    _setLoadingState();
    try {
      final response = await _apiService.getWasteCategories();
      if (response['success']) {
        _categories = (response['data'] as List)
            .map((json) => WasteCategory.fromJson(json))
            .toList();
      } else {
        _errorMessage = response['message'] ?? 'Gagal mengambil kategori';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoadingState(false);
    }
  }

  /// Mengambil semua item sampah, bisa difilter berdasarkan kategori.
  Future<void> fetchItems({String? categoryId}) async {
    _setLoadingState();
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

  /// Mengirim gambar ke server untuk diprediksi jenis sampahnya.
  Future<bool> predictWaste(File imageFile) async {
    _setLoadingState();
    _predictionResult = null; // Reset hasil sebelumnya
    try {
      final response = await _apiService.predictWaste(
        imageFile: imageFile,
        token: 'dummy_token', // Ganti dengan token asli
      );

      if (response['success']) {
        _predictionResult = response['data'];
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Prediksi gagal';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      return false;
    } finally {
      _setLoadingState(false);
    }
  }

  void _setLoadingState([bool loading = true]) {
    _isLoading = loading;
    notifyListeners();
  }
}