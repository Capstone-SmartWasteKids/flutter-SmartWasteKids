// lib/models/prediction_models.dart
import 'waste_models.dart';

class PredictionResult {
  final String predictedLabel; // Label dari model (e.g., 'plastic_bottle')
  final String
      className; // Nama kelas yang lebih mudah dibaca (e.g., 'Botol Plastik')
  final double confidence; // Skor kepercayaan (0.0 - 1.0)
  final WasteItem? suggestedWasteItem; // Item sampah yang cocok dari database

  PredictionResult({
    required this.predictedLabel,
    required this.className,
    required this.confidence,
    this.suggestedWasteItem,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      predictedLabel: json['predicted_label'] ?? '',
      className: json['class_name'] ?? '',
      confidence: double.tryParse(json['confidence'].toString()) ?? 0.0,
      suggestedWasteItem: json['suggested_waste_item'] != null
          ? WasteItem.fromJson(json['suggested_waste_item'])
          : null,
    );
  }
}
