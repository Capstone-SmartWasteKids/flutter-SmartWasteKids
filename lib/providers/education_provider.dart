import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:smartwaste/constants/api_constants.dart';
import 'package:smartwaste/models/education_model.dart'; // Import model dari file terpisah

class EducationProvider with ChangeNotifier {
  List<EducationContent> _educationContents = [];
  bool _isLoading = false;
  String? _error;

  // Getters untuk mengakses state dari luar class
  List<EducationContent> get educationContents => _educationContents;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Mengambil semua konten edukasi dari API.
  Future<void> getEducationContents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(ApiConstants.getEducationContents),
        headers: {
          'Content-Type': 'application/json',
          // Tambahkan header lain jika diperlukan, seperti token autentikasi
          // 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true) {
          final List<dynamic> data = responseData['data'];
          _educationContents = data.map((item) => EducationContent.fromJson(item)).toList();
        } else {
          _error = responseData['message'] ?? 'Gagal memuat konten edukasi';
        }
      } else {
        _error = 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Terjadi kesalahan: $e';
      debugPrint('Error in getEducationContents: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Memuat ulang konten edukasi.
  Future<void> refreshEducationContents() async {
    await getEducationContents();
  }
}

// Hapus class EducationContent dari file ini