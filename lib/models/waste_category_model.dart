class WasteCategory {
  final int categoryId;
  final String categoryName;
  final String colorCode;

  WasteCategory({
    required this.categoryId,
    required this.categoryName,
    required this.colorCode,
  });

  factory WasteCategory.fromJson(Map<String, dynamic> json) {
    return WasteCategory(
      categoryId: json['category_id'] ?? 0,
      categoryName: json['category_name'] ?? '',
      colorCode: json['color_code'] ?? '#000000',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'category_name': categoryName,
      'color_code': colorCode,
    };
  }
}