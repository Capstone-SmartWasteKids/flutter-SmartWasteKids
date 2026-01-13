import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/auth/login_page.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/widgets/custom_input.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

class ResetPasswordPage extends StatefulWidget {
  final String email;

  const ResetPasswordPage({
    super.key,
    required this.email,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Menangani proses reset password.
  Future<void> _resetPassword() async {
    // 1. Validasi form terlebih dahulu
    if (!_formKey.currentState!.validate()) return;

    // 2. Validasi kesamaan password di UI untuk feedback langsung
    if (_passwordController.text != _confirmPasswordController.text) {
      if (mounted) {
        showTopNotification(
          context,
          title: AppStrings.error,
          message: AppStrings.passwordNotMatch,
          type: NotificationType.error,
        );
      }
      return;
    }

    // 3. Dapatkan instance AuthProvider
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // 4. Bersihkan error sebelumnya
    authProvider.clearError();

    // 5. Panggil metode resetPassword dari provider
    final success = await authProvider.resetPassword(
      email: widget.email.trim().toLowerCase(),
      otp: _otpController.text.trim(), // PERBAIKAN: Gunakan parameter 'otp'
      newPassword: _passwordController.text.trim(),
    );

    // 6. Tangani hasil dari proses reset password
    if (!mounted) return;

    if (success) {
      // Reset password berhasil
      showTopNotification(
        context,
        title: "Berhasil",
        message: "Password Anda telah berhasil direset",
        type: NotificationType.success,
      );

      // Tunggu sebentar agar notifikasi terlihat
      await Future.delayed(const Duration(seconds: 2));

      // Navigasi kembali ke halaman login dan ganti seluruh stack
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (Route<dynamic> route) => false,
        );
      }
    } else {
      // Jika reset gagal, tampilkan pesan error dari AuthProvider
      final error = authProvider.errorMessage ?? "Terjadi kesalahan";

      // Tampilkan notifikasi yang berbeda jika OTP kadaluarsa
      if (error.toLowerCase().contains("kadaluarsa")) {
        showTopNotification(
          context,
          title: "OTP Kadaluarsa",
          message: "Silakan minta kode OTP baru",
          type: NotificationType.warning,
        );
      } else {
        showTopNotification(
          context,
          title: AppStrings.error,
          message: error,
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
                top: 80.0, bottom: 20.0, right: 10.0, left: 10.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - 40,
              ),
              child: IntrinsicHeight(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Animation
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Lottie.asset(
                            'assets/animations/Scanning.json',
                            height: 180,
                            repeat: true,
                          ),
                          Positioned(
                            top: 10,
                            right: 20,
                            child: Icon(
                              Icons.star,
                              color: AppColors.accentYellow,
                              size: 30,
                            ),
                          ),
                          Positioned(
                            bottom: 15,
                            left: 15,
                            child: Icon(
                              Icons.star,
                              color: AppColors.accentYellow,
                              size: 25,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),

                      // Title
                      const Text(
                        "Reset Password",
                        style: AppTextStyles.heading1,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Masukkan kode OTP dan password baru Anda",
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),

                      // OTP Input
                      CustomInput(
                        label: "Kode OTP",
                        controller: _otpController,
                        prefixIcon: Icons.verified_user,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Kode OTP harus diisi";
                          }
                          if (value.length < 6) {
                            return "Kode OTP harus 6 digit";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // New Password Input
                      CustomInput(
                        label: "Password Baru",
                        controller: _passwordController,
                        obscureText: true,
                        prefixIcon: Icons.lock,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Password baru harus diisi";
                          }
                          if (value.length < 6) {
                            return AppStrings.weakPassword;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Confirm Password Input
                      CustomInput(
                        label: "Konfirmasi Password Baru",
                        controller: _confirmPasswordController,
                        obscureText: true,
                        prefixIcon: Icons.lock_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Konfirmasi password harus diisi";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),

                      // Reset Password Button
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, child) {
                          return CustomButton(
                            text: "Reset Password",
                            onPressed:
                                authProvider.isLoading ? null : _resetPassword,
                            isLoading: authProvider.isLoading,
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Back to Login
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                    builder: (_) => const LoginPage()),
                                (route) => false,
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_back,
                                  color: AppColors.accentYellow,
                                  size: 18,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  "Kembali ke Login",
                                  style: TextStyle(
                                    color: AppColors.accentYellow,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),

                      // Footer
                      Padding(
                        padding: const EdgeInsets.only(bottom: 30),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.eco,
                              color: AppColors.accentYellow,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.eco,
                              color: AppColors.accentYellow,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.eco,
                              color: AppColors.accentYellow,
                              size: 24,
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
        ),
      ),
    );
  }
}
