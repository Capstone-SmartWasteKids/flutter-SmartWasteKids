// lib/pages/detect/detect_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/prediction_models.dart';
import 'package:smartwaste/pages/detect/ar_disposal_page.dart'; // Halaman AR simulasi
import 'package:smartwaste/providers/prediction_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';
import 'package:smartwaste/widgets/common/custom_button.dart';

class DetectPage extends StatefulWidget {
  const DetectPage({Key? key}) : super(key: key);

  @override
  _DetectPageState createState() => _DetectPageState();
}

class _DetectPageState extends State<DetectPage> {
  final ImagePicker _picker = ImagePicker();
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() {
    _flutterTts.setLanguage("id-ID"); // Set bahasa ke Indonesia
    _flutterTts.setPitch(1.0);
  }

  Future<void> _speak(String text) async {
    await _flutterTts.speak(text);
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);
      context.read<PredictionProvider>().setImage(imageFile);
      context.read<PredictionProvider>().predictWaste(context);
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Kamera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galeri'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deteksi Sampah'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Consumer<PredictionProvider>(
              builder: (context, provider, child) {
                if (provider.selectedImage != null) {
                  return Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          provider.selectedImage!,
                          height: 250,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (provider.isPredicting)
                        const CircularProgressIndicator()
                      else if (provider.predictionResult != null)
                        _buildPredictionResult(provider.predictionResult!)
                      else if (provider.errorMessage != null)
                        Text(
                          provider.errorMessage!,
                          style: const TextStyle(color: AppColors.error),
                          textAlign: TextAlign.center,
                        ),
                    ],
                  );
                }
                return Container(
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.image, size: 100, color: Colors.grey),
                );
              },
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Pilih Gambar',
              onPressed: _showImageSourceActionSheet,
            ),
            const SizedBox(height: 16),
            Consumer<PredictionProvider>(
              builder: (context, provider, child) {
                if (provider.predictionResult != null) {
                  return Column(
                    children: [
                      CustomButton(
                        text: 'Baca Hasil',
                        onPressed: () => _speak(
                            'Ini adalah ${provider.predictionResult!.className} dengan tingkat kepercayaan ${provider.predictionResult!.confidence.toStringAsFixed(2)}'),
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: 'Mulai Buang Sampah (AR)',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ArDisposalPage(
                                wasteItem: provider.predictionResult!.suggestedWasteItem,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPredictionResult(PredictionResult result) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hasil Deteksi:',
              style: AppTextStyles.headline6,
            ),
            const SizedBox(height: 8),
            Text(
              result.className,
              style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              'Tingkat Kepercayaan: ${(result.confidence * 100).toStringAsFixed(1)}%',
              style: AppTextStyles.bodyText2,
            ),
          ],
        ),
      ),
    );
  }
}