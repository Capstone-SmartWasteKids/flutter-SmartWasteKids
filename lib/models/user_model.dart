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
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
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
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}