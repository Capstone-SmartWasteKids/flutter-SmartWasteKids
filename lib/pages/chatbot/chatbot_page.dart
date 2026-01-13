
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

// Model untuk menyimpan data pesan
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.text, required this.isUser, required this.timestamp});
}

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  // Controller untuk input field
  final TextEditingController _textController = TextEditingController();
  // List untuk menyimpan seluruh percakapan
  final List<ChatMessage> _messages = [];
  // Controller untuk scroll view
  final ScrollController _scrollController = ScrollController();
  // State untuk menampilkan indikator typing
  bool _isTyping = false;

  // Daftar respons bot yang bisa dipilih secara acak untuk sapaan
  final List<String> _greetingResponses = [
    "Halo! Aku Eco-Bot, siap membantumu belajar tentang sampah! 🌱",
    "Hai, teman! Ada yang bisa Eco-Bot bantu tentang daur ulang? ♻️",
    "Senang bertemu denganmu! Tanyakan apa saja tentang sampah, ya! 😊",
  ];

  @override
  void initState() {
    super.initState();
    // Kirim pesan sapaan awal dari bot saat halaman dibuka
    _addBotMessage(_greetingResponses[Random().nextInt(_greetingResponses.length)]);
  }

  @override
  void dispose() {
    // Bersihkan controller saat widget dihapus
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Fungsi untuk menggulir ke bagian bawah (pesan terbaru)
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Fungsi untuk menambahkan pesan pengguna
  void _handleSubmitted(String text) {
    if (text.trim().isEmpty) return;

    _textController.clear();
    _addUserMessage(text);
    _generateBotResponse(text);
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.insert(0, ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));
    });
    _scrollToBottom();
  }

  void _addBotMessage(String text) {
    setState(() {
      _messages.insert(0, ChatMessage(text: text, isUser: false, timestamp: DateTime.now()));
    });
    _scrollToBottom();
  }

  // Fungsi untuk membuat respons bot
  void _generateBotResponse(String userMessage) {
    setState(() {
      _isTyping = true;
    });

    // Simulasi delay untuk memberikan kesan bot "berpikir"
    Timer(const Duration(seconds: 1, milliseconds: 500), () {
      String response = _getBotResponse(userMessage.toLowerCase());
      setState(() {
        _isTyping = false;
        _addBotMessage(response);
      });
    });
  }

  // Logika sederhana untuk menentukan respons bot
  String _getBotResponse(String message) {
    if (message.contains('halo') || message.contains('hai')) {
      return "Hai lagi! Ada yang ingin kamu tanyakan? 😊";
    } else if (message.contains('plastik')) {
      return "Sampah plastik termasuk sampah anorganik, lho. Bisa didaur ulang jadi barang baru, seperti mainan atau pot bunga! 🧸";
    } else if (message.contains('kertas')) {
      return "Bagus! Kertas adalah sampah yang bisa didaur ulang. Jangan lupa pisahkan dari sampah basah ya! 📄";
    } else if (message.contains('organik')) {
      return "Sampah organik seperti sisa makanan dan daun bisa jadi kompos. Ini sangat baik untuk tanaman! 🌿";
    } else if (message.contains('anorganik')) {
      return "Sampah anorganik seperti plastik, kaca, dan kaleng tidak mudah hancur. Sebaiknya kita daur ulang agar tidak jadi polusi. ♻️";
    } else if (message.contains('daur ulang') || message.contains('recycle')) {
      return "Daur ulang itu keren! Kita mengubah sampah jadi sesuatu yang baru dan bermanfaat. Ayo kita lakukan bersama! 💪";
    } else if (message.contains('terima kasih') || message.contains('makasih')) {
      return "Sama-sama! Senang bisa membantumu. Tetap jaga kebersihan ya! 🌍";
    } else {
      // Respons default jika tidak ada kata kunci yang cocok
      final List<String> fallbackResponses = [
        "Hmm, itu menarik. Coba tanyakan aku tentang 'sampah plastik' atau 'sampah organik'!",
        "Aku belum terlalu paham itu. Tapi aku tahu banyak tentang memilah sampah! Mau tahu?",
        "Coba katakan 'organik' atau 'anorganik', aku akan jelaskan! 🤖",
      ];
      return fallbackResponses[Random().nextInt(fallbackResponses.length)];
    }
  }

  // Widget untuk membangun tampilan pesan
  Widget _buildMessage(ChatMessage message) {
    final Container messageBubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: message.isUser ? Colors.blue[300] : Colors.green[300],
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(15.0),
          topRight: const Radius.circular(15.0),
          bottomLeft: message.isUser ? const Radius.circular(15.0) : const Radius.circular(0.0),
          bottomRight: message.isUser ? const Radius.circular(0.0) : const Radius.circular(15.0),
        ),
      ),
      child: Text(
        message.text,
        style: const TextStyle(color: Colors.white, fontSize: 16.0),
      ),
    );

    if (message.isUser) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(child: messageBubble),
          const SizedBox(width: 8.0),
          // Avatar pengguna (bisa diganti dengan gambar profil)
          const CircleAvatar(
            backgroundColor: Colors.grey,
            child: Icon(Icons.person, color: Colors.white),
          ),
        ],
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Avatar Bot
          const CircleAvatar(
            backgroundColor: Colors.lightGreen,
            child: Icon(Icons.smart_toy, color: Colors.white),
          ),
          const SizedBox(width: 8.0),
          Flexible(child: messageBubble),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.smart_toy, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Eco-Bot',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        backgroundColor: Colors.green[600],
        elevation: 0,
      ),
      body: Column(
        children: [
          // Daftar pesan
          Flexible(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              reverse: true, // Agar pesan terbaru ada di bawah
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (_, int index) => _buildMessage(_messages[index]),
            ),
          ),
          // Indikator typing
          if (_isTyping)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.lightGreen,
                    child: Icon(Icons.smart_toy, color: Colors.white, size: 20),
                  ),
                  SizedBox(width: 8),
                  Text("Eco-Bot sedang mengetik..."),
                  SizedBox(width: 8),
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                ],
              ),
            ),
          // Divider untuk memisahkan area pesan dan input
          const Divider(height: 1.0),
          // Area input pesan
          _buildTextComposer(),
        ],
      ),
    );
  }

  // Widget untuk membangun area input teks
  Widget _buildTextComposer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30.0),
      ),
      child: Row(
        children: [
          Flexible(
            child: TextField(
              controller: _textController,
              onSubmitted: _handleSubmitted,
              decoration: const InputDecoration.collapsed(
                hintText: 'Ketik pesan...',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.green),
            onPressed: () => _handleSubmitted(_textController.text),
          ),
        ],
      ),
    );
  }
}