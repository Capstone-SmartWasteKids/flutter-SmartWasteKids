// lib/models/chatbot_models.dart

class ChatMessage {
  final String text;
  final bool isFromUser;

  ChatMessage({required this.text, required this.isFromUser});
}

class ChatbotResponse {
  final String reply;

  ChatbotResponse({required this.reply});

  factory ChatbotResponse.fromJson(Map<String, dynamic> json) {
    return ChatbotResponse(
      reply: json['reply'] ?? 'Maaf, saya tidak mengerti.',
    );
  }
}