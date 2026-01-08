import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/widgets/custom_input.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

class ProfileEditPage extends StatefulWidget {
  // FIX 1: Gunakan 'super.key' untuk sintaks Dart modern yang lebih ringkas.
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final TextEditingController _namaLengkapController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // FIX 2: Menambahkan pemeriksaan 'mounted' untuk mematikan peringatan
    // 'use_build_context_synchronously'. Ini adalah praktik yang baik
    // untuk memastikan widget masih ada sebelum menggunakan 'context'.
    if (mounted) {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      if (user != null) {
        _namaLengkapController.text = user.namaLengkap;
        _emailController.text = user.email;
      }
    }
  }

  @override
  void dispose() {
    _namaLengkapController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final success = await authProvider.updateProfile({
      'nama_lengkap': _namaLengkapController.text,
      'email': _emailController.text,
    });

    if (success) {
      if (mounted) {
        showTopNotification(
          context,
          title: "Profil Diperbarui",
          message: "Profil Anda berhasil diperbarui",
          type: NotificationType.success,
        );
      }
      
      await Future.delayed(const Duration(seconds: 2));
      
      if (mounted) {
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        showTopNotification(
          context,
          title: "Gagal Memperbarui",
          message: authProvider.errorMessage ?? AppStrings.unknownError,
          type: NotificationType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Edit Profil",
                        style: AppTextStyles.heading2.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Profile Form
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      // FIX 3: Ganti 'withOpacity' dengan 'withValues(alpha: ...)' 
                      // untuk menghindari peringatan deprecated dan menghindari kehilangan presisi warna.
                      color: AppColors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Avatar
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                Icons.person,
                                color: AppColors.primaryGreen,
                                size: 50,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: AppColors.accentYellow,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.camera_alt,
                                    color: AppColors.primaryGreen,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Full Name Input
                        CustomInput(
                          label: AppStrings.fullName,
                          controller: _namaLengkapController,
                          prefixIcon: Icons.person,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppStrings.fullNameRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        
                        // Email Input
                        CustomInput(
                          label: AppStrings.email,
                          controller: _emailController,
                          prefixIcon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppStrings.emailRequired;
                            }
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                              return AppStrings.invalidEmail;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 30),
                        
                        // Update Button
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, child) {
                            return CustomButton(
                              text: "Simpan Perubahan",
                              onPressed: _updateProfile,
                              isLoading: authProvider.isLoading,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Change Password Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Keamanan",
                          style: AppTextStyles.heading3,
                        ),
                        
                        const SizedBox(height: 15),
                        
                        Text(
                          "Ubah Password",
                          style: AppTextStyles.body2,
                        ),
                        
                        const SizedBox(height: 10),
                        
                        Text(
                          "Ubah password akun Anda secara berkala untuk menjaga keamanan",
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                        
                        const SizedBox(height: 15),
                        
                        CustomButton(
                          text: "Ubah Password",
                          onPressed: () {
                            // TODO: Navigate to change password page
                            // Ini adalah tempat untuk menambahkan navigasi ke halaman ubah password di masa depan.
                          },
                          backgroundColor: AppColors.white,
                          textColor: AppColors.primaryGreen,
                          width: double.infinity,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}