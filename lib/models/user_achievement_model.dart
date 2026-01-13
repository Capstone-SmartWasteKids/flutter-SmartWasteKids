/// Represents a user's unlocked achievement from the `penghargaan_users` table.
class UserAchievement {
  final int idPenghargaanUsers;
  final int idUsers;
  final int idPenghargaan;
  final int poinPenghargaan;
  final bool statusTarget; // true if unlocked, false otherwise

  UserAchievement({
    required this.idPenghargaanUsers,
    required this.idUsers,
    required this.idPenghargaan,
    required this.poinPenghargaan,
    required this.statusTarget,
  });

  factory UserAchievement.fromJson(Map<String, dynamic> json) {
    return UserAchievement(
      idPenghargaanUsers: json['id_penghargaan_users'] ?? 0,
      idUsers: json['id_users'] ?? 0,
      idPenghargaan: json['id_penghargaan'] ?? 0,
      poinPenghargaan: json['poin_penghargaan'] ?? 0,
      statusTarget:
          (json['status_target'] ?? 0) == 1, // Convert tinyint to bool
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_penghargaan_users': idPenghargaanUsers,
      'id_users': idUsers,
      'id_penghargaan': idPenghargaan,
      'poin_penghargaan': poinPenghargaan,
      'status_target': statusTarget ? 1 : 0, // Convert bool to tinyint
    };
  }

  UserAchievement copyWith({
    int? idPenghargaanUsers,
    int? idUsers,
    int? idPenghargaan,
    int? poinPenghargaan,
    bool? statusTarget,
  }) {
    return UserAchievement(
      idPenghargaanUsers: idPenghargaanUsers ?? this.idPenghargaanUsers,
      idUsers: idUsers ?? this.idUsers,
      idPenghargaan: idPenghargaan ?? this.idPenghargaan,
      poinPenghargaan: poinPenghargaan ?? this.poinPenghargaan,
      statusTarget: statusTarget ?? this.statusTarget,
    );
  }
}

/// A combined model for a user's achievement with its full details.
/// Useful for API responses that JOIN `penghargaan_users` and `penghargaan`.
class UserAchievementWithDetails extends UserAchievement {
  final String judulPenghargaan;
  final String? deskripsiPenghargaan;
  final String? badgeAssets;

  UserAchievementWithDetails({
    required int idPenghargaanUsers,
    required int idUsers,
    required int idPenghargaan,
    required int poinPenghargaan,
    required bool statusTarget,
    required this.judulPenghargaan,
    this.deskripsiPenghargaan,
    this.badgeAssets,
  }) : super(
          idPenghargaanUsers: idPenghargaanUsers,
          idUsers: idUsers,
          idPenghargaan: idPenghargaan,
          poinPenghargaan: poinPenghargaan,
          statusTarget: statusTarget,
        );

  factory UserAchievementWithDetails.fromJson(Map<String, dynamic> json) {
    return UserAchievementWithDetails(
      idPenghargaanUsers: json['id_penghargaan_users'] ?? 0,
      idUsers: json['id_users'] ?? 0,
      idPenghargaan: json['id_penghargaan'] ?? 0,
      poinPenghargaan: json['poin_penghargaan'] ?? 0,
      statusTarget: (json['status_target'] ?? 0) == 1,
      judulPenghargaan: json['judul_penghargaan'] ?? '',
      deskripsiPenghargaan: json['deskripsi_penghargaan'],
      badgeAssets: json['badge_assets'],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final baseJson = super.toJson();
    baseJson.addAll({
      'judul_penghargaan': judulPenghargaan,
      'deskripsi_penghargaan': deskripsiPenghargaan,
      'badge_assets': badgeAssets,
    });
    return baseJson;
  }
}
