import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;

import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/constants/api_constants.dart';
import 'package:smartwaste/pages/detect/waste_description_page.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/widgets/loading_indicator.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isDetecting = false;

  final ImagePicker _imagePicker = ImagePicker();
  // Hapus _baseUrl yang hardcoded di sini

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _initializeServices();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initializeServices() async {
    await _initializeCamera();
    if (mounted) setState(() {});
  }

  // ================= CAMERA =================

  Future<void> _initializeCamera() async {
    final permission = await Permission.camera.request();
    if (!permission.isGranted) {
      _showNotification(
        "Izin Diperlukan",
        "Aplikasi memerlukan izin kamera.",
        NotificationType.warning,
      );
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (mounted) {
        setState(() => _isCameraInitialized = true);
        _animationController.forward();
      }
    } catch (e) {
      _showNotification(
        "Error Kamera",
        "Gagal menginisialisasi kamera: ${e.toString()}",
        NotificationType.error,
      );
    }
  }

  Future<void> _switchCamera() async {
    if (_cameraController == null) return;

    final cameras = await availableCameras();
    if (cameras.length < 2) {
      _showNotification(
        "Info",
        "Hanya satu kamera tersedia.",
        NotificationType.warning,
      );
      return;
    }

    final newIndex =
        cameras.indexOf(_cameraController!.description) == 0 ? 1 : 0;

    await _cameraController!.dispose();
    _cameraController = CameraController(
      cameras[newIndex],
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    if (mounted) setState(() {});
  }

  // ================= IMAGE ACTION =================

  Future<void> _captureImage() async {
    if (_isDetecting ||
        _cameraController == null ||
        !_cameraController!.value.isInitialized) return;

    setState(() => _isDetecting = true);

    try {
      final image = await _cameraController!.takePicture();
      await _detectWaste(image);
    } catch (e) {
      _showNotification(
        "Error Kamera",
        "Gagal mengambil gambar: ${e.toString()}",
        NotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _isDetecting = false);
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        await _detectWaste(image);
      }
    } catch (e) {
      _showNotification(
        "Error Galeri",
        "Gagal memilih gambar: ${e.toString()}",
        NotificationType.error,
      );
    }
  }

  // ================= DETECTION (YANG DIPERBAIKI) =================

  Future<void> _detectWaste(XFile image) async {
    try {
      // Gunakan URL dari AppConstants
      final uri = Uri.parse('${ApiConstants.baseUrl}/api/waste/predict');

      // Buat request multipart
      var request = http.MultipartRequest('POST', uri);

      // Tambahkan file gambar ke request
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          image.path,
        ),
      );

      // --- PERUBAHAN: Tambahkan user_id jika ada ---
      // Anda perlu mendapatkan user_id dari tempat penyimpanan状态管理 (misalnya Provider)
      // Contoh: final userProvider = Provider.of<UserProvider>(context, listen: false);
      // if (userProvider.user != null) {
      //   request.fields['user_id'] = userProvider.user!.id.toString();
      // }
      // Untuk sementara, kita biarkan kosong dulu.
      request.fields['user_id'] = '1'; // Ganti dengan user ID yang sebenarnya

      // --- PERUBAHAN: Tambahkan timeout untuk mencegah hang ---
      var response = await request.send().timeout(const Duration(seconds: 30));

      // Baca response
      var responseData = await response.stream.bytesToString();
      var jsonResponse = jsonDecode(responseData);

      // --- PERUBAHAN: Tambahkan print untuk debugging ---
      print('Status Code: ${response.statusCode}');
      print('Response Body: $responseData');

      // Periksa status code dan isi response
      if (response.statusCode == 200) {
        if (jsonResponse['success'] == true) {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WasteDescriptionPage(
                  imageFile: File(image.path),
                  detectionResult: jsonResponse,
                ),
              ),
            );
          }
        } else {
          // Server merespons sukses (200) tapi ada kesalahan logis
          throw Exception(jsonResponse['message'] ?? 'Kesalahan dari server.');
        }
      } else {
        // Server merespons dengan error code (400, 500, dll)
        throw Exception(jsonResponse['error'] ?? 'Server mengalami kesalahan.');
      }
    } on SocketException {
      // Error khusus untuk tidak ada koneksi internet
      _showNotification(
        "Error Koneksi",
        "Tidak ada koneksi internet. Periksa jaringan Anda.",
        NotificationType.error,
      );
    } on HttpException {
      _showNotification(
        "Error Server",
        "Tidak dapat terhubung ke server. Periksa URL backend Anda.",
        NotificationType.error,
      );
    } catch (e) {
      _showNotification(
        "Error Deteksi",
        "Gagal mendeteksi sampah: ${e.toString()}",
        NotificationType.error,
      );
    } finally {
      // Pastikan _isDetecting selalu di-reset
      if (mounted) {
        setState(() {
          _isDetecting = false;
        });
      }
    }
  }

  // ================= UI =================

  void _showNotification(String title, String message, NotificationType type) {
    if (!mounted) return;
    showTopNotification(
      context,
      title: title,
      message: message,
      type: type,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_isCameraInitialized && _cameraController != null)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.white),
                  SizedBox(height: 16),
                  Text(
                    "Mempersiapkan Kamera...",
                    style: TextStyle(color: AppColors.white),
                  ),
                ],
              ),
            ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const Spacer(),
                _buildControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
          ),
          const SizedBox(width: 10),
          Text(
            "Deteksi Sampah",
            style: AppTextStyles.heading2.copyWith(color: AppColors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      children: [
        FadeTransition(
          opacity: _animationController,
          child: Lottie.asset(
            'assets/animations/Scan Matrix.json',
            width: 250,
            height: 400,
          ),
        ),
        const SizedBox(height: 30),
        if (_isDetecting)
          const LoadingIndicator(message: "Mendeteksi...")
        else
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildControlButton(
                  text: "",
                  icon: Icons.photo_library,
                  onPressed: _pickImageFromGallery,
                ),
                _buildCaptureButton(),
                _buildControlButton(
                  text: "",
                  icon: Icons.flip_camera_android,
                  onPressed: _switchCamera,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildControlButton({
    String? text,
    required IconData icon,
    VoidCallback? onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 62,
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: AppColors.primaryGreen,
        ),
      ),
    );
  }

  Widget _buildCaptureButton() {
    return InkWell(
      onTap: _captureImage,
      customBorder: const CircleBorder(),
      child: Container(
        width: 80,
        height: 80,
        decoration: const BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.camera_alt,
          color: AppColors.primaryGreen,
          size: 40,
        ),
      ),
    );
  }
}
