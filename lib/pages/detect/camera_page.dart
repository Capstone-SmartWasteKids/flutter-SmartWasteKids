import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/detect/waste_description_page.dart';
import 'package:smartwaste/providers/waste_provider.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

/// Halaman kamera untuk mengambil foto sampah dan mendeteksinya.
class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late CameraController _cameraController;
  late Future<void> _initializeControllerFuture;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Dapatkan daftar kamera yang tersedia
    availableCameras().then((cameras) {
      if (cameras.isNotEmpty) {
        // Gunakan kamera belakang secara default
        _cameraController = CameraController(
          cameras.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.back,
            orElse: () => cameras.first,
          ),
          ResolutionPreset.high,
        );
        _initializeControllerFuture = _cameraController.initialize();
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    // Pastikan untuk membuang controller saat widget dihapus
    _cameraController.dispose();
    super.dispose();
  }

  Future<void> _onCaptureButtonPressed() async {
    if (_isProcessing) return;

    try {
      // Ambil gambar
      final XFile imageFile = await _cameraController.takePicture();
      setState(() {
        _isProcessing = true;
      });

      // Convert XFile to File
      final file = File(imageFile.path);

      // Kirim gambar ke WasteProvider untuk diprediksi
      final wasteProvider = Provider.of<WasteProvider>(context, listen: false);
      final success = await wasteProvider.predictWaste(file);

      if (mounted) {
        if (success && wasteProvider.predictionResult != null) {
          // Jika prediksi berhasil, navigasi ke halaman deskripsi
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => WasteDescriptionPage(
                imageData: wasteProvider.predictionResult!,
                imageFile: imageFile,
              ),
            ),
          );
        } else {
          // Jika gagal, tampilkan notifikasi error
          showTopNotification(
            context,
            title: "Deteksi Gagal",
            message: wasteProvider.errorMessage.isNotEmpty
                ? wasteProvider.errorMessage
                : 'Terjadi kesalahan.',
            type: NotificationType.error,
          );
          setState(() {
            _isProcessing = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        showTopNotification(
          context,
          title: "Error",
          message: "Gagal mengambil gambar: $e",
          type: NotificationType.error,
        );
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Preview Kamera
          FutureBuilder<void>(
            future: _initializeControllerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }
                return CameraPreview(_cameraController);
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          ),

          // Overlay UI
          if (_isCameraInitialized)
            SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back,
                              color: AppColors.white),
                        ),
                        const Spacer(),
                        Text(
                          "Deteksi Sampah",
                          style: AppTextStyles.heading2
                              .copyWith(color: AppColors.white),
                        ),
                        const Spacer(),
                        // Ikon placeholder untuk flash
                        IconButton(
                          onPressed: () async {
                            // TODO: Implementasikan logika flash
                          },
                          icon: Icon(Icons.flash_on, color: AppColors.white),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Indikator Area Deteksi
                  Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.white, width: 2),
                      borderRadius: BorderRadius.circular(125),
                    ),
                    child: _isProcessing
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : null,
                  ),

                  const Spacer(),

                  // Tombol Capture
                  Padding(
                    padding: const EdgeInsets.only(bottom: 30.0),
                    child: GestureDetector(
                      onTap: _isProcessing ? null : _onCaptureButtonPressed,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          color: AppColors.primaryGreen,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
