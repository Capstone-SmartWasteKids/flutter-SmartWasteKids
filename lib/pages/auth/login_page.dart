// lib/pages/auth/login_page.dart

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/pages/auth/register_page.dart';
import 'package:smartwaste/pages/auth/forgot_password_page.dart';
import 'package:smartwaste/pages/home/home_page.dart';
import 'package:smartwaste/providers/auth_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

// LOGIKA: Enum dan struktur logis Anda dipertahankan sepenuhnya
enum _ViewState { waving, loginForm }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  LoginPageState createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  // LOGIKA: Semua properti dan metode Anda dipertahankan
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscure = true;

  late _ViewState _currentView;

  @override
  void initState() {
    super.initState();
    _currentView = _ViewState.waving;
    _switchToFormAfterDelay();
  }

  void _switchToFormAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _currentView = _ViewState.loginForm;
        });
      }
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _navigateToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const HomePage()),
      (Route<dynamic> route) => false,
    );
  }

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.login(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        context: context,
        onSuccess: _navigateToHome,
      );

      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(authProvider.errorMessage ?? 'Login gagal, coba lagi ya!'),
            backgroundColor:
                AppColors.error, // UI: Gunakan AppColors untuk konsistensi
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  Future<void> _loginWithGoogle() async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.signInWithGoogle(
      context: context,
      onSuccess: _navigateToHome,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              authProvider.errorMessage ?? 'Login Google gagal, coba lagi ya!'),
          backgroundColor:
              AppColors.error, // UI: Gunakan AppColors untuk konsistensi
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // UI: Gunakan struktur Scaffold dengan gradien dari desain kita
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF0D3D0D), // Very dark green
              const Color(0xFF1A5C1A), // Dark green
              const Color(0xFF2E7D32), // Medium dark green
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        // LOGIKA: AnimatedSwitcher Anda dipertahankan untuk mengontrol tampilan
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: _buildCurrentView(),
          ),
        ),
      ),
    );
  }

  // LOGIKA: Metode ini tidak berubah
  Widget _buildCurrentView() {
    switch (_currentView) {
      case _ViewState.waving:
        return const WavingAnimationView(key: ValueKey('waving_animation'));
      case _ViewState.loginForm:
        return LoginFormView(
          key: const ValueKey('login_form'),
          formKey: _formKey,
          usernameController: _usernameController,
          passwordController: _passwordController,
          isObscure: _isObscure,
          onObscureChanged: () {
            setState(() {
              _isObscure = !_isObscure;
            });
          },
          onLogin: _login,
          onLoginWithGoogle: _loginWithGoogle,
        );
    }
  }
}

// UI: Widget untuk animasi tetap sederhana
class WavingAnimationView extends StatelessWidget {
  const WavingAnimationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      'assets/animations/waving-hand.json',
      width: 250,
      height: 250,
      repeat: true,
    );
  }
}

// UI: Widget ini akan menggunakan desain form yang kita buat sebelumnya
class LoginFormView extends StatelessWidget {
  const LoginFormView({
    super.key,
    required this.formKey,
    required this.usernameController,
    required this.passwordController,
    required this.isObscure,
    required this.onObscureChanged,
    required this.onLogin,
    required this.onLoginWithGoogle,
  });

  // LOGIKA: Semua parameter dan callback Anda dipertahankan
  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool isObscure;
  final VoidCallback onObscureChanged;
  final Future<void> Function() onLogin;
  final Future<void> Function() onLoginWithGoogle;

  @override
  Widget build(BuildContext context) {
    // UI: Gunakan inputDecoration yang kita rancang sebelumnya
    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.1),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
      prefixIconColor: Colors.white,
      suffixIconColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
    );

    // UI: Gunakan SingleChildScrollView untuk mencegah overflow
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // UI: Teks sapaan dengan gaya sebelumnya
            Text(
              'Hai, Sobat Hijau! 👋',
              style: AppTextStyles.headline1.copyWith(
                fontSize: 32,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Ayo login dan buat bumi kita hijau!',
              style: AppTextStyles.bodyText1.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // UI: Gunakan TextFormField untuk kontrol yang lebih baik
            TextFormField(
              controller: usernameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Username nggak boleh kosong, ya!';
                }
                return null;
              },
              style: const TextStyle(fontSize: 16, color: Colors.white),
              cursorColor: Colors.white,
              decoration: inputDecoration.copyWith(
                labelText: 'Username',
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: passwordController,
              obscureText: isObscure,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password nggak boleh kosong, ya!';
                }
                return null;
              },
              style: const TextStyle(fontSize: 16, color: Colors.white),
              cursorColor: Colors.white,
              decoration: inputDecoration.copyWith(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    isObscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: onObscureChanged, // LOGIKA: Gunakan callback
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ForgotPasswordPage(),
                    ),
                  );
                },
                child: Text(
                  'Lupa Password?',
                  style: AppTextStyles.bodyText2.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                return SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    // LOGIKA: Gunakan callback yang sudah diperbarui
                    onPressed: authProvider.isLoading
                        ? null
                        : () async => await onLogin(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1A5C1A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: authProvider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Color(0xFF1A5C1A),
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'LOGIN',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text(
                    "ATAU",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                return SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.login, color: Colors.white),
                    label: const Text(
                      'Masuk dengan Google',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.7)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    // LOGIKA: Gunakan callback yang sudah diperbarui
                    onPressed: authProvider.isLoading
                        ? null
                        : () async => await onLoginWithGoogle(),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Belum punya akun? ',
                  style: AppTextStyles.bodyText2.copyWith(
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterPage(),
                      ),
                    );
                  },
                  child: Text(
                    'Daftar dulu, yuk!',
                    style: AppTextStyles.bodyText2.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
