import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/widgets/custom_input.dart';
import 'package:smartwaste/widgets/notification_widget.dart';
import 'package:image_picker/image_picker.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final _namaLengkapController = TextEditingController();
  final _emailController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  File? _profileImage;
  bool _showPasswordForm = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (user != null) {
      _namaLengkapController.text = user.namaLengkap;
      _emailController.text = user.email;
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
    final user = authProvider.user;

    if (user == null) return;

    // PERBAIKAN: Kirim userId dan token yang benar
    final token = await authProvider.getToken();
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Token tidak ditemukan')),
      );
      return;
    }
    final success = await authProvider.updateProfile(
      namaLengkap: _namaLengkapController.text,
      email: _emailController.text,
    );

    if (mounted) {
      if (success) {
        showTopNotification(
          context,
          title: "Profil Diperbarui",
          message: "Profil Anda berhasil diperbarui",
          type: NotificationType.success,
        );
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) Navigator.pop(context);
      } else {
        showTopNotification(
          context,
          title: "Gagal Memperbarui",
          message: authProvider.errorMessage,
          type: NotificationType.error,
        );
      }
    }
  }

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    if (user == null) return;

    // PERBAIKAN: Kirim userId dan token yang benar
    final token = await authProvider.getToken();
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Token tidak ditemukan')),
      );
      return;
    }
    final success = await authProvider.changePassword(
      oldPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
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
          message: authProvider.errorMessage,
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
                        icon: const Icon(Icons.arrow_back,
                            color: AppColors.white),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Edit Profil",
                        style: AppTextStyles.heading2
                            .copyWith(color: AppColors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Profile Form
                  _buildProfileForm(),
                  const SizedBox(height: 30),

                  // Change Password Section
                  _buildPasswordSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileForm() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        return Container(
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
            children: [
              // Avatar
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_profileImage != null)
                        ClipOval(
                          child: Image.file(_profileImage!,
                              width: 100, height: 100, fit: BoxFit.cover),
                        )
                      // PERBAIKAN: Gunakan 'fotoProfile' dan tampilkan dari network jika ada
                      else if (user?.fotoProfile != null &&
                          user!.fotoProfile!.isNotEmpty)
                        ClipOval(
                          child: Image.network(
                            user.fotoProfile!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const CircularProgressIndicator(
                                  color: AppColors.primaryGreen);
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.person,
                                  color: AppColors.primaryGreen, size: 50);
                            },
                          ),
                        )
                      else
                        Icon(Icons.person,
                            color: AppColors.primaryGreen, size: 50),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: AppColors.accentYellow,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.camera_alt,
                              color: AppColors.primaryGreen, size: 16),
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
          ),
        );
      },
    );
  }

  Widget _buildPasswordSection() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Container(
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
              Text("Keamanan", style: AppTextStyles.heading3),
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
                          if (value != _newPasswordController.text) {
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
                              onPressed: () =>
                                  setState(() => _showPasswordForm = false),
                              backgroundColor: AppColors.grey,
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
                  onPressed: () => setState(() => _showPasswordForm = true),
                  backgroundColor: AppColors.white,
                  textColor: AppColors.primaryGreen,
                  width: double.infinity,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
