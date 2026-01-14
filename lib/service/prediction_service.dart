// lib/service/prediction_service.dart

import 'dart:io';
import 'package:smartwaste/core/network/api_service.dart';

/// Service untuk menangani prediksi AI.
class PredictionService {
  final ApiService _apiService;

  PredictionService(this._apiService);

  /// Mengirim gambar ke backend untuk diprediksi jenis sampahnya.
  Future<Map<String, dynamic>> predictWaste({
    required File imageFile,
    required String token,
  }) async {
    return _apiService.predictWaste(imageFile: imageFile, token: token);
  }
}