/// Represents a user level from the `level_user` table.
class UserLevel {
  final int idLevel;
  final String namaLevel;
  final int pointMin;
  final int pointMax;

  UserLevel({
    required this.idLevel,
    required this.namaLevel,
    required this.pointMin,
    required this.pointMax,
  });

  factory UserLevel.fromJson(Map<String, dynamic> json) {
    return UserLevel(
      idLevel: json['id_level'] ?? 0,
      namaLevel: json['nama_level'] ?? '',
      pointMin: json['point_min'] ?? 0,
      pointMax: json['point_max'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_level': idLevel,
      'nama_level': namaLevel,
      'point_min': pointMin,
      'point_max': pointMax,
    };
  }

  UserLevel copyWith({
    int? idLevel,
    String? namaLevel,
    int? pointMin,
    int? pointMax,
  }) {
    return UserLevel(
      idLevel: idLevel ?? this.idLevel,
      namaLevel: namaLevel ?? this.namaLevel,
      pointMin: pointMin ?? this.pointMin,
      pointMax: pointMax ?? this.pointMax,
    );
  }
}