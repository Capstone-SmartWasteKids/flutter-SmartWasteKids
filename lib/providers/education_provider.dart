import 'package:flutter/foundation.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/models/education_model.dart';

class EducationProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<EducationContent> _contents = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  List<EducationContent> get contents => _contents;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  /// Mengambil semua konten edukasi.
  Future<void> fetchContents() async {
    _setLoadingState();
    try {
      final response = await _apiService.getEducationContents();
      if (response['success']) {
        _contents = (response['data'] as List)
            .map((json) => EducationContent.fromJson(json))
            .toList();
      } else {
        _errorMessage = response['message'] ?? 'Gagal mengambil konten edukasi';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoadingState(false);
    }
  }

  void _setLoadingState([bool loading = true]) {
    _isLoading = loading;
    notifyListeners();
  }
}