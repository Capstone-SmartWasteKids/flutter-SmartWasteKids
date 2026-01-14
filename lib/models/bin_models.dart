// lib/models/bin_models.dart
import 'waste_models.dart';

class Bin {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final WasteCategory category; // Tipe sampah yang diterima
  final bool isActive;

  Bin({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.category,
    this.isActive = true,
  });

  factory Bin.fromJson(Map<String, dynamic> json) {
    return Bin(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
      category: WasteCategory.fromJson(json['category']),
      isActive: json['is_active'] ?? true,
    );
  }
}