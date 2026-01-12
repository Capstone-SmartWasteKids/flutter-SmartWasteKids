class User {
  final int id;
  final String namaLengkap;
  final String email;
  final String? googleId;
  final String username;
  final String? passwordHash;
  final String level;
  final int currentPoints;
  final int avatarId;
  final String? otpCode;
  final String? photoUrl; // Tambahkan field untuk URL foto profil
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.namaLengkap,
    required this.email,
    this.googleId,
    required this.username,
    this.passwordHash,
    required this.level,
    required this.currentPoints,
    required this.avatarId,
    this.otpCode,
    this.photoUrl, // Tambahkan field untuk URL foto profil
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      namaLengkap: json['nama_lengkap'] ?? '',
      email: json['email'] ?? '',
      googleId: json['google_id'],
      username: json['username'] ?? '',
      passwordHash: json['password_hash'],
      level: json['level'] ?? 'Pemula',
      currentPoints: json['current_points'] ?? 0,
      avatarId: json['avatar_id'] ?? 1,
      otpCode: json['otp_code'],
      photoUrl: json['photo_url'], // Tambahkan parsing untuk URL foto profil
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_lengkap': namaLengkap,
      'email': email,
      'google_id': googleId,
      'username': username,
      'password_hash': passwordHash,
      'level': level,
      'current_points': currentPoints,
      'avatar_id': avatarId,
      'otp_code': otpCode,
      'photo_url': photoUrl, // Tambahkan serialisasi untuk URL foto profil
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Metode copyWith untuk memperbarui objek User dengan nilai baru
  User copyWith({
    int? id,
    String? namaLengkap,
    String? email,
    String? googleId,
    String? username,
    String? passwordHash,
    String? level,
    int? currentPoints,
    int? avatarId,
    String? otpCode,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      email: email ?? this.email,
      googleId: googleId ?? this.googleId,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      level: level ?? this.level,
      currentPoints: currentPoints ?? this.currentPoints,
      avatarId: avatarId ?? this.avatarId,
      otpCode: otpCode ?? this.otpCode,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
