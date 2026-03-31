import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/models/waste_item_model.dart';
import 'package:smartwaste/providers/activity_provider.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';

/// Halaman detail yang menampilkan hasil prediksi sampah.
/// Menampilkan gambar, informasi sampah, dan opsi untuk mencatat aktivitas.
class WasteDescriptionPage extends StatefulWidget {
  final Map<String, dynamic> imageData;
  final XFile imageFile;

  const WasteDescriptionPage({
    super.key,
    required this.imageData,
    required this.imageFile,
  });

  @override
  State<WasteDescriptionPage> createState() => _WasteDescriptionPageState();
}

class _WasteDescriptionPageState extends State<WasteDescriptionPage> {
  @override
  Widget build(BuildContext context) {
    // Konversi data dari API ke model WasteItemWithCategory
    final wasteDetails = WasteItemWithCategory.fromJson(widget.imageData);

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
                      icon:
                          const Icon(Icons.arrow_back, color: AppColors.white),
                    ),
                    const Spacer(),
                    Text(
                      "Hasil Deteksi",
                      style: AppTextStyles.heading2
                          .copyWith(color: AppColors.white),
                    ),
                    const Spacer(),
                    // Tombol placeholder untuk ulangi
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.refresh, color: AppColors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Gambar Hasil
                Container(
                  width: double.infinity,
                  height: 250,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      File(widget.imageFile.path),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Informasi Sampah
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Ini adalah sampah ${wasteDetails.namaSampah.toLowerCase()}!",
                        style: AppTextStyles.heading2.copyWith(
                          color: AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Kategori: ${wasteDetails.jenisSampah}",
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 24),
                      if (wasteDetails.deskripsiSampah != null) ...[
                        Text(
                          "Deskripsi",
                          style: AppTextStyles.heading3.copyWith(
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          wasteDetails.deskripsiSampah!,
                          style: AppTextStyles.body1.copyWith(
                            color: Colors.black54,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (wasteDetails.manfaatSampah != null) ...[
                        Text(
                          "Manfaat",
                          style: AppTextStyles.heading3.copyWith(
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          wasteDetails.manfaatSampah!,
                          style: AppTextStyles.body1.copyWith(
                            color: Colors.black54,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        "Waktu Terurai",
                        style: AppTextStyles.heading3.copyWith(
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        wasteDetails.lamaTerurai ?? 'Informasi tidak tersedia',
                        style: AppTextStyles.body1.copyWith(
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Tombol Aksi
                Consumer<AuthProvider>(
                  builder: (context, authProvider, child) {
                    return Consumer<ActivityProvider>(
                      builder: (context, activityProvider, child) {
                        return CustomButton(
                          text: "Catat Aktivitas",
                          onPressed: activityProvider.isLoading
                              ? null
                              : () async {
                                  final success =
                                      await activityProvider.logActivity(
                                    userId:
                                        authProvider.user!.idUsers.toString(),
                                    wasteId: wasteDetails.idSampah,
                                  );

                                  if (success && mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content:
                                            Text('Aktivitas berhasil dicatat!'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                },
                          isLoading: activityProvider.isLoading,
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
