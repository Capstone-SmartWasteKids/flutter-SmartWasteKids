// lib/models/waste_models.dart'

class WasteCategory {
  final String id;
  final String name;
  final String description;
  final String? imageUrl;
  final int itemCount;

  WasteCategory({
    required this.id,
    required this.name,
    required this.description,
    this.imageUrl,
    this.itemCount = 0,
  });

  factory WasteCategory.fromJson(Map<String, dynamic> json) {
    return WasteCategory(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'],
      itemCount: int.tryParse(json['item_count'].toString()) ?? 0,
    );
  }
}

class WasteItem {
  final String id;
  final String name;
  final String description;
  final WasteCategory category;
  final String? imageUrl;
  final String modelLabel; // Label dari model ML

  WasteItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.imageUrl,
    required this.modelLabel,
  });

  factory WasteItem.fromJson(Map<String, dynamic> json) {
    return WasteItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: WasteCategory.fromJson(json['category']),
      imageUrl: json['image_url'],
      modelLabel: json['model_label'] ?? '',
    );
  }
}