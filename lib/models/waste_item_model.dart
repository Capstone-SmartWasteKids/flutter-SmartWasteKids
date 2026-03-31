/// Represents a waste item from the `sampah` table.
class WasteItem {
  final int idSampah;
  final int idKategori;
  final String namaSampah;
  final String? lamaTerurai;
  final String? deskripsiSampah;
  final String? manfaatSampah;
  final String? gambar;

  WasteItem({
    required this.idSampah,
    required this.idKategori,
    required this.namaSampah,
    this.lamaTerurai,
    this.deskripsiSampah,
    this.manfaatSampah,
    this.gambar,
  });

  factory WasteItem.fromJson(Map<String, dynamic> json) {
    return WasteItem(
      idSampah: json['id_sampah'] ?? 0,
      idKategori: json['id_kategori'] ?? 0,
      namaSampah: json['nama_sampah'] ?? '',
      lamaTerurai: json['lama_terurai'],
      deskripsiSampah: json['deskripsi_sampah'],
      manfaatSampah: json['manfaat_sampah'],
      gambar: json['gambar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_sampah': idSampah,
      'id_kategori': idKategori,
      'nama_sampah': namaSampah,
      'lama_terurai': lamaTerurai,
      'deskripsi_sampah': deskripsiSampah,
      'manfaat_sampah': manfaatSampah,
      'gambar': gambar,
    };
  }

  WasteItem copyWith({
    int? idSampah,
    int? idKategori,
    String? namaSampah,
    String? lamaTerurai,
    String? deskripsiSampah,
    String? manfaatSampah,
    String? gambar,
  }) {
    return WasteItem(
      idSampah: idSampah ?? this.idSampah,
      idKategori: idKategori ?? this.idKategori,
      namaSampah: namaSampah ?? this.namaSampah,
      lamaTerurai: lamaTerurai ?? this.lamaTerurai,
      deskripsiSampah: deskripsiSampah ?? this.deskripsiSampah,
      manfaatSampah: manfaatSampah ?? this.manfaatSampah,
      gambar: gambar ?? this.gambar,
    );
  }
}

/// A combined model for a waste item with its category details.
/// Useful for API responses that JOIN `sampah` and `kategori_sampah`.
class WasteItemWithCategory extends WasteItem {
  final String jenisSampah;

  WasteItemWithCategory({
    required int idSampah,
    required int idKategori,
    required String namaSampah,
    String? lamaTerurai,
    String? deskripsiSampah,
    String? manfaatSampah,
    String? gambar,
    required this.jenisSampah,
  }) : super(
          idSampah: idSampah,
          idKategori: idKategori,
          namaSampah: namaSampah,
          lamaTerurai: lamaTerurai,
          deskripsiSampah: deskripsiSampah,
          manfaatSampah: manfaatSampah,
          gambar: gambar,
        );

  factory WasteItemWithCategory.fromJson(Map<String, dynamic> json) {
    return WasteItemWithCategory(
      idSampah: json['id_sampah'] ?? 0,
      idKategori: json['id_kategori'] ?? 0,
      namaSampah: json['nama_sampah'] ?? '',
      lamaTerurai: json['lama_terurai'],
      deskripsiSampah: json['deskripsi_sampah'],
      manfaatSampah: json['manfaat_sampah'],
      gambar: json['gambar'],
      jenisSampah: json['jenis_sampah'] ?? '',
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final baseJson = super.toJson();
    baseJson['jenis_sampah'] = jenisSampah;
    return baseJson;
  }
}
