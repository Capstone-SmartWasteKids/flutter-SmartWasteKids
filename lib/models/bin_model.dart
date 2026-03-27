class Bin {
  final int binId;
  final String binType;
  final int? acceptedCategoryId;
  final String? acceptedCategoryName;
  final int basePoints;

  Bin({
    required this.binId,
    required this.binType,
    this.acceptedCategoryId,
    this.acceptedCategoryName,
    required this.basePoints,
  });

  factory Bin.fromJson(Map<String, dynamic> json) {
    return Bin(
      binId: json['bin_id'] ?? 0,
      binType: json['bin_type'] ?? '',
      acceptedCategoryId: json['accepted_category_id'],
      acceptedCategoryName: json['accepted_category_name'],
      basePoints: json['base_points'] ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bin_id': binId,
      'bin_type': binType,
      'accepted_category_id': acceptedCategoryId,
      'accepted_category_name': acceptedCategoryName,
      'base_points': basePoints,
    };
  }
}