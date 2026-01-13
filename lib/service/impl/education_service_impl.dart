import 'package:smartwaste/service/education_service.dart';
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/models/education_model.dart';

/// Implementasi dari [EducationService] yang menangani logika bisnis konten edukasi.
class EducationServiceImpl implements EducationService {
  final ApiService _apiService;

  EducationServiceImpl({required ApiService apiService})
      : _apiService = apiService;

  @override
  Future<List<EducationContent>> getContents() async {
    try {
      final response = await _apiService.getEducationContents();
      if (response['success']) {
        List<dynamic> data = response['data'];
        return data.map((json) => EducationContent.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching education contents: $e");
      return [];
    }
  }
}
