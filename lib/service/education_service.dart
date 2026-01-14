// lib/service/education_service.dart

import 'package:smartwaste/core/network/api_service.dart';

/// Service untuk menangani konten edukasi.
class EducationService {
  final ApiService _apiService;

  EducationService(this._apiService);

  /// Mengambil semua konten edukasi.
  Future<Map<String, dynamic>> getContents() async {
    return _apiService.getEducationContents();
  }

  /// Mengambil konten edukasi berdasarkan ID.
  Future<Map<String, dynamic>> getContentById({required String id}) async {
    return _apiService.getEducationContentById(id: id);
  }

  /// Mengambil konten edukasi berdasarkan kategori.
  Future<Map<String, dynamic>> getContentByCategory({required String category}) async {
    return _apiService.getEducationByCategory(category: category);
  }
}