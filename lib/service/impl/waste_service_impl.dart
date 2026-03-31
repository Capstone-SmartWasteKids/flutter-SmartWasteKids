import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:smartwaste/service/waste_service.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/models/waste_category_model.dart';
import 'package:smartwaste/models/waste_item_model.dart';

/// Implementasi dari [WasteService] yang menangani logika bisnis terkait sampah.
class WasteServiceImpl implements WasteService {
  final ApiService _apiService;

  WasteServiceImpl({required ApiService apiService}) : _apiService = apiService;

  /// Mengambil semua kategori sampah dari server.
  @override
  Future<List<WasteCategory>> getCategories() async {
    try {
      final response = await _apiService.getWasteCategories();
      if (response['success'] == true) {
        List<dynamic> data = response['data'];
        return data.map((json) => WasteCategory.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error fetching waste categories: $e");
      return [];
    }
  }

  /// Mengambil semua item sampah, bisa difilter berdasarkan kategori.
  @override
  Future<List<WasteItem>> getItems({String? categoryId}) async {
    try {
      final response = await _apiService.getWasteItems(categoryId: categoryId);
      if (response['success'] == true) {
        List<dynamic> data = response['data'];
        return data.map((json) => WasteItem.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error fetching waste items: $e");
      return [];
    }
  }

  /// Mengirim gambar ke server untuk diprediksi jenis sampahnya.
  /// Parameter [token] wajib diisi sesuai user session.
  @override
  Future<Map<String, dynamic>?> predictWaste(File imageFile, String token) async {
    try {
      final response = await _apiService.predictWaste(
        imageFile: imageFile,
        token: token,
      );

      if (response['success'] == true) {
        return response['data'] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint("Error during waste prediction: $e");
      return null;
    }
  }
}
