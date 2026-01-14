// lib/service/waste_service.dart

import 'package:smartwaste/core/network/api_service.dart';

/// Service untuk menangani data terkait sampah.
class WasteService {
  final ApiService _apiService;

  WasteService(this._apiService);

  /// Mengambil semua kategori sampah.
  Future<Map<String, dynamic>> getCategories() async {
    return _apiService.getWasteCategories();
  }

  /// Mengambil semua item sampah, bisa difilter berdasarkan kategori.
  Future<Map<String, dynamic>> getItems({String? categoryId}) async {
    return _apiService.getWasteItems(categoryId: categoryId);
  }

  /// Mengambil detail item sampah berdasarkan label dari model ML.
  Future<Map<String, dynamic>> getItemByLabel({required String modelLabel}) async {
    return _apiService.getWasteByLabel(modelLabel: modelLabel);
  }

  /// Mencatat aktivitas membuang sampah oleh pengguna.
  Future<Map<String, dynamic>> logActivity({
    required String token,
    required int wasteId,
  }) async {
    return _apiService.logActivity(token: token, wasteId: wasteId);
  }
}