// lib/providers/education_provider.dart

import 'package:flutter/foundation.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/service/api.dart';

class EducationProvider with ChangeNotifier {
  List<EducationContent> _contents = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<EducationContent> get contents => _contents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> fetchContents() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await Api.educationService.getContents();
      if (response['success']) {
        _contents = (response['data'] as List)
            .map((json) => EducationContent.fromJson(json))
            .toList();
      } else {
        _setError(response['message']);
      }
    } catch (e) {
      _setError('Gagal memuat konten edukasi: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}