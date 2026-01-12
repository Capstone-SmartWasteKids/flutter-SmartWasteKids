import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/widgets/custom_input.dart';
import 'package:smartwaste/widgets/notification_widget.dart';
import 'package:image_picker/image_picker.dart';
// Import GoogleSignIn tidak lagi diperlukan dan telah dihapus

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final TextEditingController _namaLengkapController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _passwordFormKey = GlobalKey<FormState>();

  File? _profileImage;
  bool _showPasswordForm = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (mounted) {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      if (user != null) {
        _namaLengkapController.text = user.namaLengkap;
        _emailController.text = user.email;
        // PERBAIKAN: Gunakan properti 'photoUrl' yang benar dari model User
        if (user.photoUrl != null && user.photoUrl!.isNotEmpty) {
          // Implementasi untuk memuat foto profil dari server sudah ditangani di UI
        }
      }
    }
  }

  @override
  void dispose() {
    _namaLengkapController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _profileImage = File(image.path);
      });
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Upload foto profil jika ada
    if (_profileImage != null) {
      final success = await authProvider.uploadProfilePhoto(_profileImage!);
      if (success != true) {
        if (mounted) {
          showTopNotification(
            context,
            title: "Gagal Mengunggah Foto",
            message: authProvider.errorMessage ?? AppStrings.unknownError,
            type: NotificationType.error,
          );
        }
        return; // Hentikan proses jika upload gagal
      }
    }

    // Lanjutkan update data profil
    final success = await authProvider.updateProfile({
      'nama_lengkap': _namaLengkapController.text,
      'email': _emailController.text,
    });

    if (mounted) {
      if (success) {
        showTopNotification(
          context,
          title: "Profil Diperbarui",
          message: "Profil Anda berhasil diperbarui",
          type: NotificationType.success,
        );

        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          Navigator.pop(context);
        }
      } else {
        showTopNotification(
          context,
          title: "Gagal Memperbarui",
          message: authProvider.errorMessage ?? AppStrings.unknownError,
          type: NotificationType.error,
        );
      }
    }
  }

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.changePassword(
      _currentPasswordController.text,
      _newPasswordController.text,
    );

    if (mounted) {
      if (success) {
        showTopNotification(
          context,
          title: "Password Diubah",
          message: "Password Anda berhasil diubah",
          type: NotificationType.success,
        );

        // Reset form
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();

        setState(() {
          _showPasswordForm = false;
        });
      } else {
        showTopNotification(
          context,
          title: "Gagal Mengubah Password",
          message: authProvider.errorMessage ?? AppStrings.unknownError,
          type: NotificationType.error,
        );
      }
    }
  }

  Future<void> _linkGoogleAccount() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.linkGoogleAccount();

    if (mounted) {
      if (success) {
        showTopNotification(
          context,
          title: "Akun Google Terhubung",
          message: "Akun Google Anda berhasil terhubung",
          type: NotificationType.success,
        );
      } else {
        showTopNotification(
          context,
          title: "Gagal Menghubungkan",
          message: authProvider.errorMessage ?? AppStrings.unknownError,
          type: NotificationType.error,
        );
      }
    }
  }

  Future<void> _unlinkGoogleAccount() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.unlinkGoogleAccount();

    if (mounted) {
      if (success) {
        showTopNotification(
          context,
          title: "Akun Google Diputus",
          message: "Akun Google Anda berhasil diputus",
          type: NotificationType.success,
        );
      } else {
        showTopNotification(
          context,
          title: "Gagal Memutus",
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
                    child: Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        return Column(
                          children: [
                            // Avatar
                            GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryGreen
                                      .withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (_profileImage != null)
                                      ClipOval(
                                        child: Image.file(
                                          _profileImage!,
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    else if (authProvider.user?.photoUrl !=
                                            null &&
                                        authProvider.user!.photoUrl!.isNotEmpty)
                                      ClipOval(
                                        child: Image.network(
                                          authProvider.user!.photoUrl!,
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                          loadingBuilder: (context, child,
                                              loadingProgress) {
                                            if (loadingProgress == null)
                                              return child;
                                            return const CircularProgressIndicator(
                                              color: AppColors.primaryGreen,
                                            );
                                          },
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Icon(
                                              Icons.person,
                                              color: AppColors.primaryGreen,
                                              size: 50,
                                            );
                                          },
                                        ),
                                      )
                                    else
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
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                    .hasMatch(value)) {
                                  return AppStrings.invalidEmail;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 30),

                            // Update Button
                            CustomButton(
                              text: "Simpan Perubahan",
                              onPressed: _updateProfile,
                              isLoading: authProvider.isLoading,
                            ),
                          ],
                        );
                      },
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
                    child: Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        return Column(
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
                            if (_showPasswordForm) ...[
                              Form(
                                key: _passwordFormKey,
                                child: Column(
                                  children: [
                                    CustomInput(
                                      label: "Password Saat Ini",
                                      controller: _currentPasswordController,
                                      prefixIcon: Icons.lock,
                                      obscureText: true,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return "Password saat ini harus diisi";
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 15),
                                    CustomInput(
                                      label: "Password Baru",
                                      controller: _newPasswordController,
                                      prefixIcon: Icons.lock,
                                      obscureText: true,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return "Password baru harus diisi";
                                        }
                                        if (value.length < 6) {
                                          return "Password minimal 6 karakter";
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 15),
                                    CustomInput(
                                      label: "Konfirmasi Password Baru",
                                      controller: _confirmPasswordController,
                                      prefixIcon: Icons.lock,
                                      obscureText: true,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return "Konfirmasi password harus diisi";
                                        }
                                        if (value !=
                                            _newPasswordController.text) {
                                          return "Password tidak cocok";
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 15),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: CustomButton(
                                            text: "Batal",
                                            onPressed: () {
                                              setState(() {
                                                _showPasswordForm = false;
                                              });
                                            },
                                            backgroundColor: AppColors.grey,
                                            textColor: AppColors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: CustomButton(
                                            text: "Simpan Password",
                                            onPressed: _changePassword,
                                            isLoading: authProvider.isLoading,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              )
                            ] else ...[
                              CustomButton(
                                text: "Ubah Password",
                                onPressed: () {
                                  setState(() {
                                    _showPasswordForm = true;
                                  });
                                },
                                backgroundColor: AppColors.white,
                                textColor: AppColors.primaryGreen,
                                width: double.infinity,
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Google Account Section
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
                    child: Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        final isGoogleLinked = authProvider.isGoogleLinked;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Koneksi Akun",
                              style: AppTextStyles.heading3,
                            ),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.1),
                                        blurRadius: 5,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Image.asset(
                                      'assets/images/google_logo.png',
                                      width: 24,
                                      height: 24,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Google",
                                        style: AppTextStyles.body1.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        isGoogleLinked
                                            ? "Akun Google Anda terhubung"
                                            : "Hubungkan akun Google Anda",
                                        style: AppTextStyles.body2.copyWith(
                                          color: AppColors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // PERBAIKAN: Gunakan ternary operator untuk mengembalikan CustomButton
                                isGoogleLinked
                                    ? CustomButton(
                                        text: "Putuskan",
                                        onPressed: _unlinkGoogleAccount,
                                        backgroundColor: AppColors.white,
                                        textColor: Colors.red,
                                        width: 100,
                                        isLoading: authProvider.isLoading,
                                      )
                                    : CustomButton(
                                        text: "Hubungkan",
                                        onPressed: _linkGoogleAccount,
                                        backgroundColor: AppColors.white,
                                        textColor: AppColors.primaryGreen,
                                        width: 100,
                                        isLoading: authProvider.isLoading,
                                      ),
                              ],
                            ),
                          ],
                        );
                      },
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
