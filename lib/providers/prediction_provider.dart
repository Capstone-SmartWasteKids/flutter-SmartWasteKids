// lib/providers/prediction_provider.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/service/api.dart';

import 'package:smartwaste/providers/auth_provider.dart';

class PredictionProvider with ChangeNotifier {
  File? _selectedImage;
  bool _isPredicting = false;
  PredictionResult? _predictionResult;
  String? _errorMessage;

  // Getters
  File? get selectedImage => _selectedImage;
  bool get isPredicting => _isPredicting;
  PredictionResult? get predictionResult => _predictionResult;
  String? get errorMessage => _errorMessage;

  void setImage(File? image) {
    _selectedImage = image;
    _predictionResult = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> predictWaste(BuildContext context) async {
    if (_selectedImage == null) {
      _setError('Pilih gambar terlebih dahulu!');
      return;
    }

    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) {
      _setError('Anda harus login untuk menggunakan fitur ini.');
      return;
    }

    _isPredicting = true;
    _errorMessage = null;
    _predictionResult = null;
    notifyListeners();

    try {
      final response = await Api.predictionService.predictWaste(
        imageFile: _selectedImage!,
        token: token,
      );

      if (response['success']) {
        _predictionResult = PredictionResult.fromJson(response['data']);
      } else {
        _setError(response['message'] ?? 'Prediksi gagal');
      }
    } catch (e) {
      _setError('Terjadi kesalahan saat prediksi: $e');
    } finally {
      _isPredicting = false;
      notifyListeners();
    }
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }
}
