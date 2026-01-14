// lib/pages/detect/detect_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/models/prediction_models.dart';
import 'package:smartwaste/pages/detect/ar_disposal_page.dart';
import 'package:smartwaste/providers/prediction_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class DetectPage extends StatefulWidget {
  const DetectPage({super.key});

  @override
  DetectPageState createState() => DetectPageState();
}

class DetectPageState extends State<DetectPage> {
  final ImagePicker _picker = ImagePicker();
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() {
    _flutterTts.setLanguage("id-ID");
    _flutterTts.setPitch(1.0);
  }

  Future<void> _speak(String text) async {
    await _flutterTts.speak(text);
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null && mounted) {
      final imageFile = File(pickedFile.path);
      if (mounted) {
        context.read<PredictionProvider>().setImage(imageFile);
        context.read<PredictionProvider>().predictWaste(context);
      }
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A5C1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_camera, color: Colors.white),
                title:
                    const Text('Kamera', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title:
                    const Text('Galeri', style: TextStyle(color: Colors.white)),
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
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0D3D0D),
                  Color(0xFF1A5C1A),
                  Color(0xFF2E7D32),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // PERBAIKAN: Ganti withValues dengan withOpacity
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // PERBAIKAN: Ganti withValues dengan withOpacity
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          SafeArea(
            child: Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 60),
                  Text(
                    'Deteksi Sampah',
                    style: AppTextStyles.headline1.copyWith(
                      fontSize: 32,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        // PERBAIKAN: Ganti withValues dengan withOpacity
                        Shadow(
                          color: Colors.black.withOpacity(0.3),
                          offset: const Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ambil foto atau pilih dari galeri untuk mendeteksi jenis sampah',
                    style: AppTextStyles.bodyText1.copyWith(
                      // PERBAIKAN: Ganti withValues dengan withOpacity
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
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
                              const CircularProgressIndicator(
                                  color: Colors.white)
                            else if (provider.predictionResult != null)
                              _buildPredictionResult(provider.predictionResult!)
                            else if (provider.errorMessage != null)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  // PERBAIKAN: Ganti withValues dengan withOpacity
                                  color: AppColors.error.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.error),
                                ),
                                child: Text(
                                  provider.errorMessage!,
                                  style: const TextStyle(color: Colors.white),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                          ],
                        );
                      }
                      return Container(
                        height: 250,
                        decoration: BoxDecoration(
                          // PERBAIKAN: Ganti withValues dengan withOpacity
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            // PERBAIKAN: Ganti withValues dengan withOpacity
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // PERBAIKAN: Ganti withValues dengan withOpacity
                              Icon(Icons.image,
                                  size: 80,
                                  color: Colors.white.withOpacity(0.7)),
                              const SizedBox(height: 8),
                              Text(
                                'Belum ada gambar',
                                // PERBAIKAN: Ganti withValues dengan withOpacity
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.7)),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _showImageSourceActionSheet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1A5C1A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Pilih Gambar',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Consumer<PredictionProvider>(
                    builder: (context, provider, child) {
                      if (provider.predictionResult != null) {
                        final result = provider.predictionResult!;
                        final speakText =
                            'Ini adalah ${result.className} dengan tingkat kepercayaan ${result.confidence.toStringAsFixed(2)}';

                        return Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.volume_up,
                                    color: Colors.white),
                                label: const Text(
                                  'Baca Hasil',
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: OutlinedButton.styleFrom(
                                  // PERBAIKAN: Ganti withValues dengan withOpacity
                                  side: BorderSide(
                                      color: Colors.white.withOpacity(0.7)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () => _speak(speakText),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF1A5C1A),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ArDisposalPage(
                                        wasteItem: provider.predictionResult!
                                            .suggestedWasteItem,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Mulai Buang Sampah (AR)'),
                              ),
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
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionResult(PredictionResult result) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        // PERBAIKAN: Ganti withValues dengan withOpacity
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          // PERBAIKAN: Ganti withValues dengan withOpacity
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Color(0xFF4CAF50)),
              const SizedBox(width: 8),
              Text(
                'Hasil Deteksi:',
                style: AppTextStyles.headline6.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            result.className,
            style: AppTextStyles.bodyText1.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tingkat Kepercayaan: ${(result.confidence * 100).toStringAsFixed(1)}%',
            style: AppTextStyles.bodyText2.copyWith(
              // PERBAIKAN: Ganti withValues dengan withOpacity
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}
