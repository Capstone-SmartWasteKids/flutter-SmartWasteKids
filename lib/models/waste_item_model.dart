// waste_item_model.dart
class WasteItem {
  final int wasteId;
  final String wasteName;
  final String modelLabel;
  final int? categoryId;
  final String? categoryName;
  final String? colorCode;
  final String? decompositionTime;
  final String? description;
  final String? funFact;
  final String? imageUrl;

  WasteItem({
    required this.wasteId,
    required this.wasteName,
    required this.modelLabel,
    this.categoryId,
    this.categoryName,
    this.colorCode,
    this.decompositionTime,
    this.description,
    this.funFact,
    this.imageUrl,
  });

  factory WasteItem.fromJson(Map<String, dynamic> json) {
    return WasteItem(
      wasteId: json['waste_id'] ?? 0,
      wasteName: json['waste_name'] ?? '',
      modelLabel: json['model_label'] ?? '',
      categoryId: json['category_id'],
      categoryName: json['category_name'],
      colorCode: json['color_code'],
      decompositionTime: json['decomposition_time'],
      description: json['description'],
      funFact: json['fun_fact'],
      imageUrl: json['image_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'waste_id': wasteId,
      'waste_name': wasteName,
      'model_label': modelLabel,
      'category_id': categoryId,
      'category_name': categoryName,
      'color_code': colorCode,
      'decomposition_time': decompositionTime,
      'description': description,
      'fun_fact': funFact,
      'image_url': imageUrl,
    };
  }
}