class User {
  final int idUsers;
  final String namaLengkap;
  final String username;
  final String? passwordHash;
  final String email;
  final String? googleId;
  final String role;
  final String? fotoProfile;
  final int currentLevel;
  final DateTime buatAkun;
  final DateTime updateAkun;

  User({
    required this.idUsers,
    required this.namaLengkap,
    required this.username,
    this.passwordHash,
    required this.email,
    this.googleId,
    required this.role,
    this.fotoProfile,
    required this.currentLevel,
    required this.buatAkun,
    required this.updateAkun,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      idUsers: json['id_users'] ?? 0,
      namaLengkap: json['nama_lengkap'] ?? '',
      username: json['username'] ?? '',
      passwordHash: json['password_hash'],
      email: json['email'] ?? '',
      googleId: json['google_id'],
      role: json['role'] ?? 'users',
      fotoProfile: json['foto_profile'],
      currentLevel: json['current_level'] ?? 1,
      buatAkun:
          DateTime.parse(json['buat_akun'] ?? DateTime.now().toIso8601String()),
      updateAkun: DateTime.parse(
          json['update_akun'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_users': idUsers,
      'nama_lengkap': namaLengkap,
      'username': username,
      'password_hash': passwordHash,
      'email': email,
      'google_id': googleId,
      'role': role,
      'foto_profile': fotoProfile,
      'current_level': currentLevel,
      'buat_akun': buatAkun.toIso8601String(),
      'update_akun': updateAkun.toIso8601String(),
    };
  }

  // Metode copyWith untuk memperbarui objek User dengan nilai baru
  User copyWith({
    int? idUsers,
    String? namaLengkap,
    String? username,
    String? passwordHash,
    String? email,
    String? googleId,
    String? role,
    String? fotoProfile,
    int? currentLevel,
    DateTime? buatAkun,
    DateTime? updateAkun,
  }) {
    return User(
      idUsers: idUsers ?? this.idUsers,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      email: email ?? this.email,
      googleId: googleId ?? this.googleId,
      role: role ?? this.role,
      fotoProfile: fotoProfile ?? this.fotoProfile,
      currentLevel: currentLevel ?? this.currentLevel,
      buatAkun: buatAkun ?? this.buatAkun,
      updateAkun: updateAkun ?? this.updateAkun,
    );
  }

  // Metode untuk mendapatkan nama level berdasarkan current_level
  String getLevelName() {
    switch (currentLevel) {
      case 1:
        return 'Pemula';
      case 2:
        return 'Hebat';
      case 3:
        return 'Keren';
      case 4:
        return 'Super';
      case 5:
        return 'Josjis';
      case 6:
        return 'Legenda';
      default:
        return 'Pemula';
    }
  }

  // Metode untuk memeriksa apakah user adalah admin
  bool isAdmin() {
    return role == 'admin';
  }

  // Metode untuk memeriksa apakah user terhubung dengan Google
  bool isLinkedWithGoogle() {
    return googleId != null && googleId!.isNotEmpty;
  }
}
