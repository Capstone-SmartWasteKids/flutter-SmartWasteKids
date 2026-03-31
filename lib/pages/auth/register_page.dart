import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smartwaste/constants/app_constants.dart'; // Asumsikan file ini ada
import 'package:smartwaste/pages/auth/login_page.dart';
import 'package:smartwaste/pages/home/homepage.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/widgets/custom_button.dart'; // Asumsikan widget ini ada
import 'package:smartwaste/widgets/custom_input.dart'; // Asumsikan widget ini ada
import 'package:smartwaste/widgets/notification_widget.dart'; // Asumsikan widget ini ada

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _namaLengkapController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _namaLengkapController.dispose();
    super.dispose();
  }

  /// Menangani proses registrasi pengguna baru.
  /// Memanggil metode `register` dari AuthProvider.
  Future<void> _register() async {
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

    // 5. Panggil metode register dari AuthProvider
    final success = await authProvider.register(
      username: _usernameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      namaLengkap: _namaLengkapController.text,
    );

    // 6. Tangani hasil dari proses registrasi
    if (success) {
      // Registrasi berhasil, pengguna sudah otomatis login
      if (mounted) {
        showTopSuccessNotification(context, nama: _namaLengkapController.text);
        await Future.delayed(const Duration(seconds: 2));

        // Navigasi ke halaman utama dan ganti seluruh stack
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/home', // Gunakan rute bernama
          (Route<dynamic> route) => false,
        );
      }
    } else {
      // Jika registrasi gagal, tampilkan pesan error dari AuthProvider
      if (mounted) {
        showTopNotification(
          context,
          title: AppStrings.registerFailed,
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
                              color: AppColors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Lottie.asset(
                            'assets/animations/regist.json',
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

                      // App Title
                      const Text(
                        AppStrings.appName,
                        style: AppTextStyles.heading1,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Buat Akun Baru",
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.white,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 40),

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

                      // Username Input
                      CustomInput(
                        label: AppStrings.username,
                        controller: _usernameController,
                        prefixIcon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppStrings.usernameRequired;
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
                          if (value.length < 6) {
                            return AppStrings.weakPassword;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Confirm Password Input
                      CustomInput(
                        label: "Konfirmasi Password",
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

                      // Register Button
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, child) {
                          return CustomButton(
                            text: AppStrings.register,
                            onPressed:
                                authProvider.isLoading ? null : _register,
                            isLoading: authProvider.isLoading,
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Login Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            AppStrings.alreadyHaveAccount,
                            style: TextStyle(
                              color: AppColors.white.withOpacity(0.8),
                              fontSize: 16,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginPage(),
                                ),
                              );
                            },
                            child: Text(
                              AppStrings.login,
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
