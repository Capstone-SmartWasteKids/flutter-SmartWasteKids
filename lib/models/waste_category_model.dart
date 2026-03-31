/// Represents a waste category from the `kategori_sampah` table.
class WasteCategory {
  final int idKategori;
  final String jenisSampah;

  WasteCategory({
    required this.idKategori,
    required this.jenisSampah,
  });

  factory WasteCategory.fromJson(Map<String, dynamic> json) {
    return WasteCategory(
      idKategori: json['id_kategori'] ?? 0,
      jenisSampah: json['jenis_sampah'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_kategori': idKategori,
      'jenis_sampah': jenisSampah,
    };
  }

  WasteCategory copyWith({
    int? idKategori,
    String? jenisSampah,
  }) {
    return WasteCategory(
      idKategori: idKategori ?? this.idKategori,
      jenisSampah: jenisSampah ?? this.jenisSampah,
    );
  }
}