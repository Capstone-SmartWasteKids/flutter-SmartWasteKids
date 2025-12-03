class DetectedTrash {
  int? id;
  int userId;
  String imagePath;
  String typeSampah;
  bool organic;
  bool canRecycle;
  String? recycleExample;
  String detectedTime;

  DetectedTrash({
    this.id,
    required this.userId,
    required this.imagePath,
    required this.typeSampah,
    required this.organic,
    required this.canRecycle,
    this.recycleExample,
    required this.detectedTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'image_path': imagePath,
      'type_sampah': typeSampah,
      'organic': organic ? 1 : 0,
      'can_recycle': canRecycle ? 1 : 0,
      'recycle_example': recycleExample,
      'detected_time': detectedTime,
    };
  }

  factory DetectedTrash.fromMap(Map<String, dynamic> map) {
    return DetectedTrash(
      id: map['id'],
      userId: map['user_id'],
      imagePath: map['image_path'],
      typeSampah: map['type_sampah'],
      organic: map['organic'] == 1,
      canRecycle: map['can_recycle'] == 1,
      recycleExample: map['recycle_example'],
      detectedTime: map['detected_time'],
    );
  }
}
