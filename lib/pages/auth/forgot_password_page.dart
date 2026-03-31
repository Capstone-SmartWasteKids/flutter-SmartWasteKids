import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/auth/reset_password_page.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/widgets/custom_input.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// Menangani pengiriman kode OTP reset password.
  Future<void> _sendResetCode() async {
    // 1. Validasi form
    if (!_formKey.currentState!.validate()) return;

    // 2. Dapatkan instance AuthProvider
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // 3. Bersihkan error sebelumnya
    authProvider.clearError();

    // 4. Panggil metode forgotPassword dari provider
    final success = await authProvider.forgotPassword(
      email: _emailController.text,
    );

    // 5. Tangani hasil
    if (success && mounted) {
      showTopNotification(
        context,
        title: "Kode OTP Terkirim",
        message: "Kode OTP telah dikirim ke email Anda",
        type: NotificationType.success,
      );

      // Tunggu sebentar agar notifikasi terlihat
      await Future.delayed(const Duration(seconds: 2));

      // Navigasi ke halaman reset password
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ResetPasswordPage(email: _emailController.text),
          ),
        );
      }
    } else {
      // Jika gagal, tampilkan pesan error
      if (mounted) {
        showTopNotification(
          context,
          title: AppStrings.error,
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
                            'assets/animations/forget-robot.json',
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
                        "Lupa Password",
                        style: AppTextStyles.heading1,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Masukkan email Anda untuk menerima kode reset password",
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),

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

                      // Send Code Button
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, child) {
                          return CustomButton(
                            text: "Kirim Kode",
                            onPressed: authProvider.isLoading ? null : _sendResetCode,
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
                              Navigator.pop(context);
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