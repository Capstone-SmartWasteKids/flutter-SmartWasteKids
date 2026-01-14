// lib/providers/chatbot_provider.dart

import 'package:flutter/foundation.dart';
import 'package:smartwaste/models/chatbot_models.dart';
import 'package:smartwaste/service/chatbot_service.dart';

class ChatbotProvider with ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> sendMessageToBot(String message) async {
    _messages.add(ChatMessage(text: message, isFromUser: true));
    _setLoading(true);
    _setError(null);
    notifyListeners(); // Update UI dengan pesan user

    try {
      final response = await ChatbotService().sendMessage(message: message);
      _messages.add(ChatMessage(text: response.reply, isFromUser: false));
    } catch (e) {
      _setError(e.toString());
      _messages.add(ChatMessage(text: 'Maaf, terjadi kesalahan.', isFromUser: false));
    } finally {
      _setLoading(false);
    }
  }
}