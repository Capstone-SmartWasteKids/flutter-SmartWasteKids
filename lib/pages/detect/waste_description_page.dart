import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/waste_item_model.dart';
import 'package:smartwaste/models/bin_model.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/widgets/loading_indicator.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

class WasteDescriptionPage extends StatefulWidget {
  final File imageFile;
  final Map<String, dynamic> detectionResult;

  const WasteDescriptionPage({
    super.key,
    required this.imageFile,
    required this.detectionResult,
  });

  @override
  State<WasteDescriptionPage> createState() => _WasteDescriptionPageState();
}

class _WasteDescriptionPageState extends State<WasteDescriptionPage> {
  WasteItem? _wasteItem;
  Bin? _correctBin;
  bool _isSubmitting = false;
  bool _hasSubmitted = false;
  int _selectedBinId = -1;
  bool _isCorrect = false;
  int _pointsEarned = 0;

  // Variabel untuk menyimpan data mentah dari response backend
  String? _wasteType;
  double _confidence = 0.0;
  List<Map<String, dynamic>> _allResults = [];

  @override
  void initState() {
    super.initState();
    _loadWasteData();
  }

  Future<void> _loadWasteData() async {
    // 1. Ambil data hasil prediksi dari response backend
    final wasteDetailsJson = widget.detectionResult['waste_details'];
    _wasteType = widget.detectionResult['waste_type'] as String?;
    _confidence = widget.detectionResult['confidence'] as double? ?? 0.0;
    _allResults =
        widget.detectionResult['all_results'] as List<Map<String, dynamic>>? ??
            [];

    // 2. Cek apakah detail sampah ada di response
    if (wasteDetailsJson != null) {
      // 3. Konversi JSON dari backend menjadi objek WasteItem menggunakan factory fromJson
      setState(() {
        _wasteItem = WasteItem.fromJson(wasteDetailsJson);
      });

      // 4. Lanjutkan proses mendapatkan data bin jika widget masih mounted
      if (mounted) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        await userProvider.getBins();

        // Gunakan categoryId dari objek _wasteItem yang sudah lengkap
        final correctBin =
            userProvider.getBinByCategory(_wasteItem!.categoryId ?? 0);

        if (mounted) {
          setState(() {
            _correctBin = correctBin;
          });
        }
      }
    } else {
      // 5. Tampilkan notifikasi error jika data tidak ditemukan di backend
      if (mounted) {
        showTopNotification(
          context,
          title: "Data Tidak Ditemukan",
          message: widget.detectionResult['message'] ??
              "Tidak dapat mengambil detail sampah dari server.",
          type: NotificationType.error,
        );
        // Kembali ke halaman sebelumnya
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _submitSelection() async {
    if (_selectedBinId == -1 || _hasSubmitted) return;

    setState(() {
      _isSubmitting = true;
    });

    _isCorrect = _selectedBinId == _correctBin?.binId;
    _pointsEarned = _isCorrect ? (_correctBin?.basePoints ?? 10) : 0;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final success = await userProvider.logActivity(
      wasteId: _wasteItem?.wasteId ?? 0,
      binId: _selectedBinId,
      isCorrect: _isCorrect,
      pointsEarned: _pointsEarned,
    );

    if (success) {
      final achievementProvider =
          Provider.of<AchievementProvider>(context, listen: false);
      await achievementProvider
          .checkAndUnlockAchievements(userProvider.userActivities);

      if (achievementProvider.newlyUnlockedAchievements.isNotEmpty) {
        _showAchievementUnlocked(
            achievementProvider.newlyUnlockedAchievements.first);
      } else {
        _showResult();
      }
    } else {
      if (mounted) {
        showTopNotification(
          context,
          title: "Error",
          message: userProvider.errorMessage ?? "Gagal menyimpan aktivitas",
          type: NotificationType.error,
        );
      }
    }

    setState(() {
      _isSubmitting = false;
      _hasSubmitted = true;
    });
  }

  void _showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              child: Lottie.asset(
                _isCorrect
                    ? 'assets/animations/Success.json'
                    : 'assets/animations/Happy-Star C.json',
                repeat: false,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _isCorrect ? "Benar!" : "Coba Lagi!",
              style: AppTextStyles.heading2.copyWith(
                color: _isCorrect ? AppColors.success : AppColors.warning,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _isCorrect
                  ? "Kamu memilih tempat sampah yang tepat!"
                  : "Tempat sampah yang tepat adalah ${_correctBin?.binType ?? 'Tidak diketahui'}",
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
            if (_isCorrect) ...[
              const SizedBox(height: 10),
              Text(
                "Kamu mendapatkan $_pointsEarned poin!",
                style: AppTextStyles.body2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.accentYellow,
                ),
              ),
            ],
          ],
        ),
        actions: [
          CustomButton(
            text: "Lanjut",
            onPressed: () {
              Navigator.of(context).pop(); // Tutup dialog
              Navigator.of(context).pop(); // Kembali ke kamera
            },
          ),
        ],
      ),
    );
  }

  void _showAchievementUnlocked(achievement) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 150,
              height: 150,
              child: Lottie.asset('assets/animations/Happy-Star.json',
                  repeat: true),
            ),
            const SizedBox(height: 20),
            Text(
              "Pencapaian Baru!",
              style: AppTextStyles.heading2
                  .copyWith(color: AppColors.accentYellow),
            ),
            const SizedBox(height: 10),
            Text(
              achievement.title,
              style: AppTextStyles.heading3,
              textAlign: TextAlign.center,
            ),
            if (achievement.description != null) ...[
              const SizedBox(height: 10),
              Text(
                achievement.description!,
                style: AppTextStyles.body2,
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 10),
            Text(
              "+${achievement.rewardPoints} poin",
              style: AppTextStyles.body2.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.accentYellow,
              ),
            ),
          ],
        ),
        actions: [
          CustomButton(
            text: "Bagus!",
            onPressed: () {
              Navigator.of(context).pop();
              _showResult();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final bins = userProvider.bins;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back,
                          color: AppColors.white, size: 24),
                    ),
                    const SizedBox(width: 10),
                    Text("Hasil Deteksi",
                        style: AppTextStyles.heading2
                            .copyWith(color: AppColors.white)),
                  ],
                ),
                const SizedBox(height: 20),

                // Image
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5))
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.file(widget.imageFile, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 20),

                // Detection Result
                if (_wasteItem != null) ...[
                  // Main Waste Details Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 5,
                            offset: const Offset(0, 3))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                _wasteItem!.wasteName,
                                style: AppTextStyles.heading3,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                  color: _getConfidenceColor(_confidence),
                                  borderRadius: BorderRadius.circular(20)),
                              child: Text(
                                "${(_confidence * 100).toStringAsFixed(1)}%",
                                style: AppTextStyles.body2.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),

                        // Category and Color
                        if (_wasteItem!.categoryName != null ||
                            _wasteItem!.colorCode != null) ...[
                          Row(
                            children: [
                              if (_wasteItem!.colorCode != null)
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Color(int.parse(_wasteItem!
                                        .colorCode!
                                        .replaceFirst('#', '0xFF'))),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.5),
                                        width: 2),
                                  ),
                                ),
                              if (_wasteItem!.colorCode != null)
                                const SizedBox(width: 10),
                              if (_wasteItem!.categoryName != null)
                                Text(
                                  "Kategori: ${_wasteItem!.categoryName}",
                                  style: AppTextStyles.body2.copyWith(
                                    color: AppColors.primaryGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 15),
                        ],

                        // Description
                        if (_wasteItem!.description != null &&
                            _wasteItem!.description!.isNotEmpty) ...[
                          Text("Deskripsi:",
                              style: AppTextStyles.body2
                                  .copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(_wasteItem!.description!,
                              style: AppTextStyles.body2),
                          const SizedBox(height: 15),
                        ],

                        // Decomposition Time
                        if (_wasteItem!.decompositionTime != null &&
                            _wasteItem!.decompositionTime!.isNotEmpty) ...[
                          Text("Waktu Penguraian:",
                              style: AppTextStyles.body2
                                  .copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(_wasteItem!.decompositionTime!,
                              style: AppTextStyles.body2),
                          const SizedBox(height: 15),
                        ],

                        // Fun Fact
                        if (_wasteItem!.funFact != null &&
                            _wasteItem!.funFact!.isNotEmpty) ...[
                          Text("Fakta Menarik:",
                              style: AppTextStyles.body2
                                  .copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(_wasteItem!.funFact!,
                              style: AppTextStyles.body2),
                        ],
                      ],
                    ),
                  ),

                  // Other Possible Results
                  if (_allResults.length > 1) ...[
                    const SizedBox(height: 20),
                    Text("Kemungkinan Lain:",
                        style: AppTextStyles.heading3
                            .copyWith(color: AppColors.white)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        children: _allResults.skip(1).take(3).map((result) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Expanded(
                                    child: Text(result['label'] ?? '',
                                        style: AppTextStyles.body2)),
                                Text(
                                  "${(result['confidence'] * 100).toStringAsFixed(1)}%",
                                  style: AppTextStyles.body2.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _getConfidenceColor(
                                        result['confidence']),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Bin Selection Section
                  Text("Pilih Tempat Sampah yang Tepat:",
                      style: AppTextStyles.heading3
                          .copyWith(color: AppColors.white)),
                  const SizedBox(height: 15),
                  ...bins.map((bin) {
                    final isSelected = _selectedBinId == bin.binId;
                    final isCorrect = bin.binId == _correctBin?.binId;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _hasSubmitted
                              ? null
                              : () {
                                  setState(() {
                                    _selectedBinId = bin.binId;
                                  });
                                },
                          borderRadius: BorderRadius.circular(15),
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: _hasSubmitted
                                  ? (isCorrect
                                      ? AppColors.success
                                      : AppColors.error)
                                  : (isSelected
                                      ? AppColors.accentYellow
                                      : AppColors.white.withValues(alpha: 0.9)),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: _hasSubmitted
                                    ? Colors.transparent
                                    : (isSelected
                                        ? AppColors.accentAmber
                                        : Colors.transparent),
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: _hasSubmitted
                                        ? AppColors.white.withValues(alpha: 0.2)
                                        : AppColors.primaryGreen
                                            .withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _hasSubmitted
                                        ? (isCorrect
                                            ? Icons.check
                                            : Icons.close)
                                        : (isSelected
                                            ? Icons.check_circle
                                            : Icons.radio_button_unchecked),
                                    color: _hasSubmitted
                                        ? AppColors.white
                                        : AppColors.primaryGreen,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        bin.binType,
                                        style: AppTextStyles.body2.copyWith(
                                          color: _hasSubmitted
                                              ? AppColors.white
                                              : AppColors.primaryGreen,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (bin.acceptedCategoryName != null)
                                        Text(
                                          "Untuk: ${bin.acceptedCategoryName}",
                                          style: AppTextStyles.body2.copyWith(
                                            color: _hasSubmitted
                                                ? AppColors.white
                                                    .withValues(alpha: 0.8)
                                                : AppColors.primaryGreen
                                                    .withValues(alpha: 0.8),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (!_hasSubmitted)
                                  Icon(Icons.arrow_forward_ios,
                                      color: isSelected
                                          ? AppColors.primaryGreen
                                          : AppColors.grey,
                                      size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 30),

                  // Submit Button
                  if (!_hasSubmitted)
                    CustomButton(
                      text: "Periksa Jawaban",
                      onPressed:
                          _selectedBinId != -1 ? _submitSelection : () {},
                      isLoading: _isSubmitting,
                    )
                  else
                    CustomButton(
                      text: "Selesai",
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                ] else
                  const Center(
                      child: LoadingIndicator(
                          message: "Memuat informasi sampah...")),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return AppColors.success;
    if (confidence >= 0.6) return AppColors.warning;
    return AppColors.error;
  }
}
