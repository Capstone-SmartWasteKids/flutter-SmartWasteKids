import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart';
import 'package:smartwaste/pages/auth/register_page.dart';
import 'package:smartwaste/pages/auth/forgot_password_page.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart';
import 'package:smartwaste/widgets/custom_input.dart';
import 'package:smartwaste/widgets/notification_widget.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Menangani proses login dengan username dan password.
  Future<void> _login() async {
    // 1. Validasi form terlebih dahulu
    if (!_formKey.currentState!.validate()) return;

    // 2. Dapatkan instance AuthProvider tanpa mendengarkan perubahan (listen: false)
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // 3. Bersihkan error sebelumnya
    authProvider.clearError();

    // 4. Panggil metode login dari AuthProvider
    final success = await authProvider.login(
      username: _usernameController.text,
      password: _passwordController.text,
    );

    // 5. Tangani hasil dari proses login
    if (success) {
      final user = authProvider.user;
      if (user != null && mounted) {
        // Tampilkan notifikasi sukses
        showTopSuccessNotification(context, nama: user.namaLengkap);

        // Tunggu sebentar agar notifikasi terlihat
        await Future.delayed(const Duration(seconds: 2));

        // Navigasi ke halaman utama dan ganti seluruh stack
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/home', // Gunakan rute bernama
            (Route<dynamic> route) => false,
          );
        }
      }
    } else {
      // Jika login gagal, tampilkan pesan error dari AuthProvider
      if (mounted) {
        showTopNotification(
          context,
          title: AppStrings.loginFailed,
          message: authProvider.errorMessage,
          type: NotificationType.error,
        );
      }
    }
  }

  /// Menangani proses login dengan Google.
  Future<void> _loginWithGoogle() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.clearError();

    final success = await authProvider.loginWithGoogle();

    if (success && mounted) {
      final user = authProvider.user;
      if (user != null) {
        showTopSuccessNotification(context, nama: user.namaLengkap);
        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/home',
            (Route<dynamic> route) => false,
          );
        }
      }
    } else {
      if (mounted) {
        showTopNotification(
          context,
          title: AppStrings.loginFailed,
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
                            height: 30,
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Lottie.asset(
                            'assets/animations/waving-hand.json',
                            height: 150,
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

                      // App Title
                      const Text(
                        AppStrings.appName,
                        style: AppTextStyles.heading1,
                      ),
                      const SizedBox(height: 50),

                      // Username Input
                      CustomInput(
                        label: AppStrings.username,
                        controller: _usernameController,
                        prefixIcon: Icons.person,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppStrings.usernameRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Password Input
                      CustomInput(
                        label: AppStrings.password,
                        controller: _passwordController,
                        obscureText: true,
                        prefixIcon: Icons.lock,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppStrings.passwordRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),

                      // Forgot Password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ForgotPasswordPage(),
                              ),
                            );
                          },
                          child: Text(
                            AppStrings.forgotPassword,
                            style: TextStyle(
                              color: AppColors.accentYellow,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Login Button
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, child) {
                          return CustomButton(
                            text: AppStrings.login,
                            onPressed:
                                authProvider.isLoading ? null : () => _login(),
                            isLoading: authProvider.isLoading,
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Divider
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                                color: AppColors.white.withValues(alpha: 0.5)),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              AppStrings.or,
                              style: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.7),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                                color: AppColors.white.withValues(alpha: 0.5)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Google Login Button
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, child) {
                          return Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: AppColors.grey),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: authProvider.isLoading
                                    ? null
                                    : _loginWithGoogle,
                                borderRadius: BorderRadius.circular(30),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 15),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.g_mobiledata,
                                        color: Colors.blue,
                                        size: 30,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        AppStrings.loginWithGoogle,
                                        style: AppTextStyles.body1.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Register Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            AppStrings.dontHaveAccount,
                            style: TextStyle(
                              color: AppColors.white.withValues(alpha: 0.8),
                              fontSize: 16,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterPage(),
                                ),
                              );
                            },
                            child: Text(
                              AppStrings.register,
                              style: TextStyle(
                                color: AppColors.accentYellow,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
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
