import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/waste_item_model.dart';
import 'package:smartwaste/models/bin_model.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/service/waste_detection_service.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

class ArModePage extends StatefulWidget {
  const ArModePage({super.key});

  @override
  State<ArModePage> createState() => _ArModePageState();
}

class _ArModePageState extends State<ArModePage> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isDetecting = false;

  WasteDetectionService? _detectionService;

  Map<String, dynamic>? _lastDetectionResult;
  bool _isResultVisible = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _detectionService?.dispose();
    super.dispose();
  }

  // ================= INITIALIZATION =================

  Future<void> _initializeServices() async {
    await _initializeCamera();
    _detectionService = WasteDetectionService();
  }

  Future<void> _initializeCamera() async {
    final permission = await Permission.camera.request();
    if (!permission.isGranted) {
      _showNotification(
        "Izin Diperlukan",
        "Aplikasi memerlukan izin kamera untuk mode AR.",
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
      if (mounted) setState(() => _isCameraInitialized = true);
    } catch (e) {
      _showNotification(
        "Error Kamera",
        "Gagal menginisialisasi kamera.",
        NotificationType.error,
      );
    }
  }

  // ================= DETECTION =================

  Future<void> _captureAndDetect() async {
    if (_isDetecting ||
        _cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _detectionService == null) {
      return;
    }

    setState(() => _isDetecting = true);

    try {
      final image = await _cameraController!.takePicture();
      final result = await _detectionService!.runInference(File(image.path));

      if (result['confidence'] >= 0.7) {
        final wasteItem = result['wasteDetails'] as WasteItem?;
        if (wasteItem != null) {
          await _processDetectionResult(wasteItem);
        }
      }
    } catch (e) {
      _showNotification(
        "Error Deteksi",
        "Gagal mendeteksi sampah.",
        NotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _isDetecting = false);
    }
  }

  Future<void> _processDetectionResult(WasteItem wasteItem) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final correctBin = userProvider.getBinByCategory(wasteItem.categoryId ?? 0);

    setState(() {
      _lastDetectionResult = {
        'wasteItem': wasteItem,
        'correctBin': correctBin,
      };
      _isResultVisible = true;
    });

    Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isResultVisible = false;
          _lastDetectionResult = null;
        });
      }
    });
  }

  // ================= ACTIVITY =================

  Future<void> _logActivity() async {
    if (_lastDetectionResult == null) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final achievementProvider =
        Provider.of<AchievementProvider>(context, listen: false);

    final wasteItem = _lastDetectionResult!['wasteItem'] as WasteItem;
    final correctBin = _lastDetectionResult!['correctBin'] as Bin;

    final success = await userProvider.logActivity(
      wasteId: wasteItem.wasteId,
      binId: correctBin.binId,
      isCorrect: true,
      pointsEarned: correctBin.basePoints,
    );

    if (success) {
      _showNotification(
        "Berhasil",
        "+${correctBin.basePoints} poin didapatkan!",
        NotificationType.success,
      );
      await achievementProvider
          .checkAndUnlockAchievements(userProvider.userActivities);
    } else {
      _showNotification(
        "Error",
        userProvider.errorMessage ?? "Gagal menyimpan aktivitas.",
        NotificationType.error,
      );
    }
  }

  // ================= UI HELPERS =================

  void _showNotification(String title, String message, NotificationType type) {
    if (!mounted) return;
    showTopNotification(
      context,
      title: title,
      message: message,
      type: type,
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildCameraPreview(),
          _buildOverlayUI(),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (!_isCameraInitialized || _cameraController == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.white),
      );
    }

    final size = MediaQuery.of(context).size;
    final deviceRatio = size.width / size.height;

    return Center(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: size.width,
          height: size.width / _cameraController!.value.aspectRatio,
          child: CameraPreview(_cameraController!),
        ),
      ),
    );
  }

  Widget _buildOverlayUI() {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Center(
              child: !_isResultVisible
                  ? Lottie.asset(
                      'assets/animations/Scan Matrix.json',
                      width: 250,
                    )
                  : _buildDetectionResultCard(),
            ),
          ),
          _buildBottomPanel(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          Text(
            "Mode AR",
            style: AppTextStyles.heading2.copyWith(color: AppColors.white),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildDetectionResultCard() {
    final wasteItem = _lastDetectionResult!['wasteItem'] as WasteItem;
    final correctBin = _lastDetectionResult!['correctBin'] as Bin;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(wasteItem.wasteName, style: AppTextStyles.heading3),
          const SizedBox(height: 8),
          Text("Buang ke: ${correctBin.binType}", style: AppTextStyles.body2),
          const SizedBox(height: 12),
          CustomButton(
            text: "Simpan +${correctBin.basePoints} Poin",
            onPressed: _logActivity,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: CustomButton(
        text: "Deteksi Sekarang",
        onPressed: _captureAndDetect,
        isLoading: _isDetecting,
      ),
    );
  }
}
