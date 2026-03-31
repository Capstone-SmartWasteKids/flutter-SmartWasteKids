import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/detect/waste_description_page.dart';
import 'package:smartwaste/providers/waste_provider.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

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
  bool _isFlashOn = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  void _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.back,
            orElse: () => cameras.first,
          ),
          ResolutionPreset.high,
        );
        _initializeControllerFuture = _cameraController.initialize();
        await _initializeControllerFuture;
        if (mounted) setState(() => _isCameraInitialized = true);
      }
    } catch (e) {
      if (mounted) {
        showTopNotification(
          context,
          title: "Error",
          message: "Gagal mengakses kamera: $e",
          type: NotificationType.error,
        );
      }
    }
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  Future<void> _onCaptureButtonPressed() async {
    if (_isProcessing || !_isCameraInitialized) return;
    setState(() => _isProcessing = true);

    try {
      final XFile imageFile = await _cameraController.takePicture();
      final file = File(imageFile.path);

      final wasteProvider = Provider.of<WasteProvider>(context, listen: false);
      final success = await wasteProvider.predictWaste(context: context, imageFile: file);

      if (!mounted) return;

      if (success && wasteProvider.predictionResult != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => WasteDescriptionPage(
              imageFile: imageFile,
              imageData: wasteProvider.predictionResult!,
            ),
          ),
        );
      } else {
        showTopNotification(
          context,
          title: "Deteksi Gagal",
          message: wasteProvider.errorMessage.isNotEmpty
              ? wasteProvider.errorMessage
              : 'Terjadi kesalahan.',
          type: NotificationType.error,
        );
        setState(() => _isProcessing = false);
      }
    } catch (e) {
      if (!mounted) return;
      showTopNotification(
        context,
        title: "Error",
        message: "Gagal mengambil gambar: $e",
        type: NotificationType.error,
      );
      setState(() => _isProcessing = false);
    }
  }

  void _toggleFlash() async {
    if (!_isCameraInitialized) return;

    _isFlashOn = !_isFlashOn;
    try {
      await _cameraController.setFlashMode(
        _isFlashOn ? FlashMode.torch : FlashMode.off,
      );
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        showTopNotification(
          context,
          title: "Error",
          message: "Gagal mengubah flash: $e",
          type: NotificationType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          FutureBuilder<void>(
            future: _initializeControllerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                return CameraPreview(_cameraController);
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          ),
          if (_isCameraInitialized)
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: AppColors.white),
                        ),
                        const Spacer(),
                        Text(
                          "Deteksi Sampah",
                          style: AppTextStyles.heading2.copyWith(color: AppColors.white),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: _toggleFlash,
                          icon: Icon(
                            _isFlashOn ? Icons.flash_off : Icons.flash_on,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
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
                  Padding(
                    padding: const EdgeInsets.only(bottom: 30.0),
                    child: GestureDetector(
                      onTap: _onCaptureButtonPressed,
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
