// lib/service/chatbot_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:smartwaste/models/chatbot_models.dart';

class ChatbotService {
  static const String _baseUrl = 'https://chatbot.smartwastekids.com';
  static const int _timeoutSeconds = 15;

  Future<ChatbotResponse> sendMessage({required String message}) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': message}),
      ).timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        return ChatbotResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Gagal menghubungi chatbot: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}