class UserActivity {
  final int idAktivitas;
  final int idUsers;
  final int idSampah;
  final String? namaSampah;
  final int? idKategori;
  final String? jenisSampah;
  final DateTime waktuAktivitas;

  UserActivity({
    required this.idAktivitas,
    required this.idUsers,
    required this.idSampah,
    this.namaSampah,
    this.idKategori,
    this.jenisSampah,
    required this.waktuAktivitas,
  });

  factory UserActivity.fromJson(Map<String, dynamic> json) {
    return UserActivity(
      idAktivitas: json['id_aktivitas'] ?? 0,
      idUsers: json['id_users'] ?? 0,
      idSampah: json['id_sampah'] ?? 0,
      namaSampah: json['nama_sampah'],
      idKategori: json['id_kategori'],
      jenisSampah: json['jenis_sampah'],
      waktuAktivitas: DateTime.parse(
          json['waktu_aktivitas'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_aktivitas': idAktivitas,
      'id_users': idUsers,
      'id_sampah': idSampah,
      'nama_sampah': namaSampah,
      'id_kategori': idKategori,
      'jenis_sampah': jenisSampah,
      'waktu_aktivitas': waktuAktivitas.toIso8601String(),
    };
  }

  // Metode copyWith untuk memperbarui objek UserActivity dengan nilai baru
  UserActivity copyWith({
    int? idAktivitas,
    int? idUsers,
    int? idSampah,
    String? namaSampah,
    int? idKategori,
    String? jenisSampah,
    DateTime? waktuAktivitas,
  }) {
    return UserActivity(
      idAktivitas: idAktivitas ?? this.idAktivitas,
      idUsers: idUsers ?? this.idUsers,
      idSampah: idSampah ?? this.idSampah,
      namaSampah: namaSampah ?? this.namaSampah,
      idKategori: idKategori ?? this.idKategori,
      jenisSampah: jenisSampah ?? this.jenisSampah,
      waktuAktivitas: waktuAktivitas ?? this.waktuAktivitas,
    );
  }
}

// Model tambahan untuk history buang sampah
class HistoryBuangSampah {
  final int idHistory;
  final int idUsers;
  final int idSampah;
  final int idKategori;
  final int jumlah;
  final DateTime tanggal;
  final DateTime waktu;

  HistoryBuangSampah({
    required this.idHistory,
    required this.idUsers,
    required this.idSampah,
    required this.idKategori,
    required this.jumlah,
    required this.tanggal,
    required this.waktu,
  });

  factory HistoryBuangSampah.fromJson(Map<String, dynamic> json) {
    return HistoryBuangSampah(
      idHistory: json['id_history'] ?? 0,
      idUsers: json['id_users'] ?? 0,
      idSampah: json['id_sampah'] ?? 0,
      idKategori: json['id_kategori'] ?? 0,
      jumlah: json['jumlah'] ?? 1,
      tanggal:
          DateTime.parse(json['tanggal'] ?? DateTime.now().toIso8601String()),
      waktu: DateTime.parse(json['waktu'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_history': idHistory,
      'id_users': idUsers,
      'id_sampah': idSampah,
      'id_kategori': idKategori,
      'jumlah': jumlah,
      'tanggal': tanggal.toIso8601String(),
      'waktu': waktu.toIso8601String(),
    };
  }

  // Metode copyWith untuk memperbarui objek HistoryBuangSampah dengan nilai baru
  HistoryBuangSampah copyWith({
    int? idHistory,
    int? idUsers,
    int? idSampah,
    int? idKategori,
    int? jumlah,
    DateTime? tanggal,
    DateTime? waktu,
  }) {
    return HistoryBuangSampah(
      idHistory: idHistory ?? this.idHistory,
      idUsers: idUsers ?? this.idUsers,
      idSampah: idSampah ?? this.idSampah,
      idKategori: idKategori ?? this.idKategori,
      jumlah: jumlah ?? this.jumlah,
      tanggal: tanggal ?? this.tanggal,
      waktu: waktu ?? this.waktu,
    );
  }
}

// Model gabungan untuk aktivitas dengan detail sampah
class UserActivityWithDetails {
  final int idAktivitas;
  final int idUsers;
  final int idSampah;
  final String namaSampah;
  final int idKategori;
  final String jenisSampah;
  final String? deskripsiSampah;
  final String? manfaatSampah;
  final String? gambarSampah;
  final DateTime waktuAktivitas;

  UserActivityWithDetails({
    required this.idAktivitas,
    required this.idUsers,
    required this.idSampah,
    required this.namaSampah,
    required this.idKategori,
    required this.jenisSampah,
    this.deskripsiSampah,
    this.manfaatSampah,
    this.gambarSampah,
    required this.waktuAktivitas,
  });

  factory UserActivityWithDetails.fromJson(Map<String, dynamic> json) {
    return UserActivityWithDetails(
      idAktivitas: json['id_aktivitas'] ?? 0,
      idUsers: json['id_users'] ?? 0,
      idSampah: json['id_sampah'] ?? 0,
      namaSampah: json['nama_sampah'] ?? '',
      idKategori: json['id_kategori'] ?? 0,
      jenisSampah: json['jenis_sampah'] ?? '',
      deskripsiSampah: json['deskripsi_sampah'],
      manfaatSampah: json['manfaat_sampah'],
      gambarSampah: json['gambar'],
      waktuAktivitas: DateTime.parse(
          json['waktu_aktivitas'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_aktivitas': idAktivitas,
      'id_users': idUsers,
      'id_sampah': idSampah,
      'nama_sampah': namaSampah,
      'id_kategori': idKategori,
      'jenis_sampah': jenisSampah,
      'deskripsi_sampah': deskripsiSampah,
      'manfaat_sampah': manfaatSampah,
      'gambar': gambarSampah,
      'waktu_aktivitas': waktuAktivitas.toIso8601String(),
    };
  }
}
