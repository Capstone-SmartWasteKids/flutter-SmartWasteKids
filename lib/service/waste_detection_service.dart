import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert'; // Tambahkan import ini
import 'package:smartwaste/core/network/api_service.dart';
import 'package:smartwaste/models/waste_item_model.dart';
import 'package:smartwaste/constants/api_constants.dart';

class WasteDetectionService {
  // Tidak perlu variabel session, model, dll. lagi.

  // Fungsi ini menerima File dan mengirimkannya ke server untuk diprediksi
  Future<Map<String, dynamic>> runInference(File imageFile) async {
    try {
      // Buat request multipart untuk mengirim file gambar
      final request = http.MultipartRequest(
        'POST',
        // Menggunakan konstanta dari ApiConstants
        Uri.parse(ApiConstants.predictWaste),
      );

      // Lampirkan file gambar ke request
      final imageBytes = await imageFile.readAsBytes();
      final multipartFile = http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: imageFile.path.split('/').last,
      );

      request.files.add(multipartFile);

      // Kirim request ke server
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success']) {
          final predictionData = result['data'];

          // Setelah mendapat label, ambil detail lengkap dari API lainnya
          final wasteDetails = await _getWasteDetails(predictionData['label']);

          return {
            'label': predictionData['label'],
            'confidence': predictionData['confidence'],
            'wasteDetails': wasteDetails,
          };
        } else {
          throw Exception(result['message'] ?? 'Prediksi gagal');
        }
      } else {
        throw Exception(
            'Gagal terhubung ke server prediksi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error selama prediksi: $e');
    }
  }

  // Fungsi untuk mendapatkan detail sampah dari API tetap sama
  Future<WasteItem?> _getWasteDetails(String modelLabel) async {
    try {
      final apiService = ApiService();
      final response = await apiService.getWasteByLabel(modelLabel: modelLabel);

      if (response['success']) {
        return WasteItem.fromJson(response['data']);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // Dispose tidak lagi diperlukan karena tidak ada sumber daya yang perlu dibersihkan
  void dispose() {
    // Tidak ada yang perlu dibersihkan
  }
}
