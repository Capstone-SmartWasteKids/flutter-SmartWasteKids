import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/detect/waste_description_page.dart';
import 'package:smartwaste/providers/waste_provider.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

/// Halaman Mode Augmented Reality (AR) simulasi.
/// Halaman ini menempatkan UI overlay di atas tampilan kamera biasa.
/// Menggunakan kamera standar dengan UI yang menyerupai AR.
class ARModePage extends StatefulWidget {
  const ARModePage({super.key});

  @override
  State<ARModePage> createState() => _ARModePageState();
}

class _ARModePageState extends State<ARModePage> {
  late CameraController _cameraController;
  late Future<void> _initializeControllerFuture;
  bool _isCameraInitialized = false;
  bool _isScanning = false;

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
    _cameraController.dispose();
    super.dispose();
  }

  /// Mengambil gambar dari kamera dan mengirimkannya ke backend untuk prediksi.
  Future<void> _onScanButtonPressed() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
    });

    try {
      // 1. Ambil gambar dari kamera
      final XFile imageFile = await _cameraController.takePicture();

      // 2. Convert XFile to File
      final file = File(imageFile.path);

      // 3. Kirim gambar ke WasteProvider untuk prediksi
      final wasteProvider = Provider.of<WasteProvider>(context, listen: false);
      final success = await wasteProvider.predictWaste(
        context: context,
        imageFile: file,
      );

      if (mounted) {
        setState(() {
          _isScanning = false;
        });

        if (success && wasteProvider.predictionResult != null) {
          // 4. Navigasi ke halaman deskripsi jika berhasil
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
          // 5. Tampilkan notifikasi error jika gagal
          showTopNotification(
            context,
            title: "Scan Gagal",
            message: wasteProvider.errorMessage.isNotEmpty
                ? wasteProvider.errorMessage
                : 'Terjadi kesalahan.',
            type: NotificationType.error,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
        showTopNotification(
          context,
          title: "Error",
          message: "Gagal memindai: $e",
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
                  _buildHeader(),

                  const Spacer(),

                  // Viewfinder dan Indikator Scan
                  _buildViewfinder(),

                  const Spacer(),

                  // Tombol Scan
                  _buildScanButton(),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
          ),
          const Spacer(),
          Text(
            "Mode AR",
            style: AppTextStyles.heading2.copyWith(color: AppColors.white),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              // TODO: Tambahkan bantuan atau informasi tentang AR
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('Arahkan kamera ke sampah dan tekan tombol scan.'),
                  backgroundColor: AppColors.accentYellow,
                ),
              );
            },
            icon: const Icon(Icons.info_outline, color: AppColors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildViewfinder() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Sudut viewfinder (sama seperti sebelumnya)
          SizedBox(
            width: 250,
            height: 250,
            child: CustomPaint(
              painter: ARViewfinderPainter(),
            ),
          ),
          // Indikator Scan Animasi
          if (_isScanning)
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.accentYellow, width: 4),
                borderRadius: BorderRadius.circular(110),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.accentYellow,
                  strokeWidth: 4,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScanButton() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30.0),
      child: GestureDetector(
        onTap: _isScanning ? null : _onScanButtonPressed,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: _isScanning ? AppColors.grey : AppColors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(
            Icons.radar,
            color: _isScanning ? Colors.white : AppColors.primaryGreen,
            size: 40,
          ),
        ),
      ),
    );
  }
}

/// CustomPainter untuk menggambar viewfinder bergaya AR.
/// (Tidak berubah dari versi simulasi)
class ARViewfinderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final cornerLength = 30.0;

    // Sudut kiri atas
    canvas.drawPath(
      Path()
        ..moveTo(0, cornerLength)
        ..lineTo(0, 0)
        ..lineTo(cornerLength, 0),
      paint,
    );

    // Sudut kanan atas
    canvas.drawPath(
      Path()
        ..moveTo(size.width - cornerLength, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, cornerLength),
      paint,
    );

    // Sudut kiri bawah
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - cornerLength)
        ..lineTo(0, size.height)
        ..lineTo(cornerLength, size.height),
      paint,
    );

    // Sudut kanan bawah
    canvas.drawPath(
      Path()
        ..moveTo(size.width - cornerLength, size.height)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width, size.height - cornerLength),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
