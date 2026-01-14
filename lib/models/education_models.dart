// lib/models/education_models.dart

class EducationContent {
  final String id;
  final String title;
  final String content; // Bisa berupa teks panjang atau HTML
  final String category;
  final String? imageUrl;
  final String? videoUrl;
  final DateTime createdAt;

  EducationContent({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.imageUrl,
    this.videoUrl,
    required this.createdAt,
  });

  factory EducationContent.fromJson(Map<String, dynamic> json) {
    return EducationContent(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      category: json['category'] ?? '',
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}