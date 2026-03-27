class EducationContent {
  final int id;
  final String title;
  final String content;
  final String? imageUrl; // Bisa null
  final String category;
  final DateTime createdAt;

  EducationContent({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.category,
    required this.createdAt,
  });

  /// Factory constructor untuk membuat objek EducationContent dari JSON (Map).
  factory EducationContent.fromJson(Map<String, dynamic> json) {
    return EducationContent(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      imageUrl: json['image_url'], // Akan null jika tidak ada di JSON
      category: json['category'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}