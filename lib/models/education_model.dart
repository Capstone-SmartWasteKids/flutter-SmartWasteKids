/// Represents an educational content from the `edukasi` table.
class EducationContent {
  final int idEdukasi;
  final String judulEdukasi;
  final String? deskripsiEdukasi;
  final String? gambar;

  EducationContent({
    required this.idEdukasi,
    required this.judulEdukasi,
    this.deskripsiEdukasi,
    this.gambar,
  });

  factory EducationContent.fromJson(Map<String, dynamic> json) {
    return EducationContent(
      idEdukasi: json['id_edukasi'] ?? 0,
      judulEdukasi: json['judul_edukasi'] ?? '',
      deskripsiEdukasi: json['deskripsi_edukasi'],
      gambar: json['gambar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_edukasi': idEdukasi,
      'judul_edukasi': judulEdukasi,
      'deskripsi_edukasi': deskripsiEdukasi,
      'gambar': gambar,
    };
  }

  EducationContent copyWith({
    int? idEdukasi,
    String? judulEdukasi,
    String? deskripsiEdukasi,
    String? gambar,
  }) {
    return EducationContent(
      idEdukasi: idEdukasi ?? this.idEdukasi,
      judulEdukasi: judulEdukasi ?? this.judulEdukasi,
      deskripsiEdukasi: deskripsiEdukasi ?? this.deskripsiEdukasi,
      gambar: gambar ?? this.gambar,
    );
  }
}
