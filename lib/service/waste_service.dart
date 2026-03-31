import 'dart:io';
import 'package:smartwaste/models/waste_category_model.dart';
import 'package:smartwaste/models/waste_item_model.dart';

abstract class WasteService {
  /// Mengambil semua kategori sampah.
  Future<List<WasteCategory>> getCategories();

  /// Mengambil item sampah, bisa difilter berdasarkan kategori.
  Future<List<WasteItem>> getItems({String? categoryId});

  /// Memprediksi jenis sampah dari gambar.
  Future<Map<String, dynamic>?> predictWaste(File imageFile, String token);
}
