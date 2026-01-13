/// Represents an achievement from the `penghargaan` table.
class Achievement {
  final int idPenghargaan;
  final String judulPenghargaan;
  final String? deskripsiPenghargaan;
  final int targetPenghargaan;
  final int poinPenghargaan;
  final String? badgeAssets;

  Achievement({
    required this.idPenghargaan,
    required this.judulPenghargaan,
    this.deskripsiPenghargaan,
    required this.targetPenghargaan,
    required this.poinPenghargaan,
    this.badgeAssets,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      idPenghargaan: json['id_penghargaan'] ?? 0,
      judulPenghargaan: json['judul_penghargaan'] ?? '',
      deskripsiPenghargaan: json['deskripsi_penghargaan'],
      targetPenghargaan: json['target_penghargaan'] ?? 0,
      poinPenghargaan: json['poin_penghargaan'] ?? 0,
      badgeAssets: json['badge_assets'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_penghargaan': idPenghargaan,
      'judul_penghargaan': judulPenghargaan,
      'deskripsi_penghargaan': deskripsiPenghargaan,
      'target_penghargaan': targetPenghargaan,
      'poin_penghargaan': poinPenghargaan,
      'badge_assets': badgeAssets,
    };
  }

  Achievement copyWith({
    int? idPenghargaan,
    String? judulPenghargaan,
    String? deskripsiPenghargaan,
    int? targetPenghargaan,
    int? poinPenghargaan,
    String? badgeAssets,
  }) {
    return Achievement(
      idPenghargaan: idPenghargaan ?? this.idPenghargaan,
      judulPenghargaan: judulPenghargaan ?? this.judulPenghargaan,
      deskripsiPenghargaan: deskripsiPenghargaan ?? this.deskripsiPenghargaan,
      targetPenghargaan: targetPenghargaan ?? this.targetPenghargaan,
      poinPenghargaan: poinPenghargaan ?? this.poinPenghargaan,
      badgeAssets: badgeAssets ?? this.badgeAssets,
    );
  }
}
