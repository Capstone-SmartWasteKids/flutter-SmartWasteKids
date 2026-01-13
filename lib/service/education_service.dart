import 'package:smartwaste/models/education_model.dart';

abstract class EducationService {
  /// Mengambil semua konten edukasi.
  Future<List<EducationContent>> getContents();
}