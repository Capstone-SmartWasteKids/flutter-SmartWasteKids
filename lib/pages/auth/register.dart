import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart'; // 1. Import Google Sign In
import '../home/homepage.dart';
import 'login.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // 1. Controller untuk mengambil input user
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Variable untuk status loading
  bool _isLoading = false;

  // 2. Inisialisasi Google Sign In (KHUSUS WEB: WAJIB ADA clientId)
  // Samakan Client ID ini dengan yang ada di login.dart
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId:
        '775555245380-jmplaqurqk3dc7jaukpudpup38ifh2v4.apps.googleusercontent.com',
    scopes: ['email', 'https://www.googleapis.com/auth/userinfo.profile'],
  );

  // URL Backend
  String baseUrl = 'http://127.0.0.1:5001';

  // --- FUNGSI 1: REGISTER MANUAL (FORM) ---
  Future<void> _registerUser() async {
    if (_namaController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      _showTopNotification(
        title: "Oops!",
        message: "Semua kolom (termasuk Username) harus diisi!",
        type: NotificationType.warning,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nama_lengkap": _namaController.text,
          "email": _emailController.text,
          "username": _usernameController.text,
          "password": _passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        if (!mounted) return;

        // Tampilkan notifikasi sukses dengan animasi Lottie
        _showTopSuccessNotification(data['nama_lengkap']);

        // Delay sebelum navigasi agar user bisa melihat animasi
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
            );
          }
        });
      } else {
        if (!mounted) return;
        _showTopNotification(
          title: "Registrasi Gagal",
          message: data['message'] ?? "Periksa kembali data Anda",
          type: NotificationType.error,
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showTopNotification(
        title: "Koneksi Error",
        message: "Terjadi kesalahan koneksi: $e",
        type: NotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- FUNGSI 2: REGISTER/LOGIN DENGAN GOOGLE (WEB FIXED) ---
  Future<void> _handleGoogleRegister() async {
    try {
      // A. Trigger Popup Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) return; // User batal

      setState(() => _isLoading = true);

      // B. Kirim ke Backend (/google-login akan auto-register jika user belum ada)
      final response = await http.post(
        Uri.parse('$baseUrl/google-login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": googleUser.email,
          "google_id": googleUser.id,
          "nama_lengkap": googleUser.displayName ?? "User Google",
        }),
      );

      final data = jsonDecode(response.body);

      // C. Cek Respon
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Jika sukses via Google, langsung masuk ke Homepage
        if (!mounted) return;

        // Tampilkan notifikasi sukses dengan animasi Lottie
        _showTopSuccessNotification(data['data']['nama_lengkap']);

        // Delay sebelum navigasi agar user bisa melihat animasi
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const Homepage()),
            );
          }
        });
      } else {
        if (!mounted) return;
        _showTopNotification(
          title: "Google Login Gagal",
          message:
              data['message'] ?? "Terjadi kesalahan saat login dengan Google",
          type: NotificationType.error,
        );
        _googleSignIn.disconnect();
      }
    } catch (error) {
      if (!mounted) return;
      print("Error Google: $error");
      _showTopNotification(
        title: "Error Google Sign-In",
        message: "Error Google Sign-In: $error",
        type: NotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Helper: Tampilkan Notifikasi Kustom di Atas
  void _showTopNotification({
    required String title,
    required String message,
    required NotificationType type,
  }) {
    if (!mounted) return;

    OverlayEntry? overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => TopNotification(
        title: title,
        message: message,
        type: type,
        onDismiss: () {
          overlayEntry?.remove();
        },
      ),
    );

    Overlay.of(context).insert(overlayEntry!);

    // Auto dismiss setelah 4 detik
    Future.delayed(const Duration(seconds: 4), () {
      overlayEntry?.remove();
    });
  }

  // Helper: Tampilkan Notifikasi Sukses dengan Animasi Lottie di Atas
  void _showTopSuccessNotification(String nama) {
    if (!mounted) return;

    OverlayEntry? overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => TopSuccessNotification(
        nama: nama,
        onDismiss: () {
          overlayEntry?.remove();
        },
      ),
    );

    Overlay.of(context).insert(overlayEntry!);

    // Auto dismiss setelah 3 detik
    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry?.remove();
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - 40,
              ),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // --- ANIMASI LOTTIE ---
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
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
                            color: Colors.yellow[600] ?? Colors.amber,
                            size: 30,
                          ),
                        ),
                        Positioned(
                          bottom: 15,
                          left: 15,
                          child: Icon(
                            Icons.star,
                            color: Colors.yellow[600] ?? Colors.amber,
                            size: 25,
                          ),
                        ),
                        Positioned(
                          top: 30,
                          left: 25,
                          child: Icon(
                            Icons.star,
                            color: Colors.yellow[600] ?? Colors.amber,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "Daftar SmartWasteKids",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // --- INPUT FORM ---
                    _buildInputContainer(
                      child: TextField(
                        controller: _namaController,
                        decoration: _buildInputDecoration(
                          "Nama Lengkap",
                          Icons.person,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInputContainer(
                      child: TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _buildInputDecoration("Email", Icons.email),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInputContainer(
                      child: TextField(
                        controller: _usernameController,
                        decoration: _buildInputDecoration(
                          "Username",
                          Icons.account_circle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInputContainer(
                      child: TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: _buildInputDecoration(
                          "Password",
                          Icons.lock,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // --- TOMBOL REGISTER MANUAL ---
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.yellow.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _registerUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow[600] ?? Colors.amber,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Register",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- DIVIDER ATAU ---
                    Row(
                      children: [
                        Expanded(
                          child: Divider(color: Colors.white.withOpacity(0.5)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            "ATAU",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(color: Colors.white.withOpacity(0.5)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // --- TOMBOL GOOGLE REGISTER (ACTIVE) ---
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.grey.shade300),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        // PANGGIL FUNGSI GOOGLE REGISTER
                        onPressed: _isLoading ? null : _handleGoogleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.grey[800],
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 0,
                        ),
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
                              "Daftar dengan Google",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // --- LINK KE LOGIN ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Sudah punya akun?",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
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
                            "Login",
                            style: TextStyle(
                              color: Colors.yellow[600] ?? Colors.amber,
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
                            color: Colors.yellow[600] ?? Colors.amber,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.eco,
                            color: Colors.yellow[600] ?? Colors.amber,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.eco,
                            color: Colors.yellow[600] ?? Colors.amber,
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
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Color(0xFF1B5E20)),
      border: InputBorder.none,
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 15, right: 10),
        child: Icon(icon, color: Color(0xFF1B5E20), size: 24),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
    );
  }
}

// Enum untuk tipe notifikasi
enum NotificationType { success, error, warning }

// Widget notifikasi di atas
class TopNotification extends StatefulWidget {
  final String title;
  final String message;
  final NotificationType type;
  final VoidCallback onDismiss;

  const TopNotification({
    Key? key,
    required this.title,
    required this.message,
    required this.type,
    required this.onDismiss,
  }) : super(key: key);

  @override
  State<TopNotification> createState() => _TopNotificationState();
}

class _TopNotificationState extends State<TopNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color iconColor;
    IconData iconData;
    Color starColor;

    switch (widget.type) {
      case NotificationType.success:
        backgroundColor = Colors.green;
        iconColor = Colors.white;
        iconData = Icons.check_circle;
        starColor = Colors.yellow;
        break;
      case NotificationType.error:
        backgroundColor = Colors.red;
        iconColor = Colors.white;
        iconData = Icons.error;
        starColor = Colors.yellow;
        break;
      case NotificationType.warning:
        backgroundColor = Colors.orange;
        iconColor = Colors.white;
        iconData = Icons.warning;
        starColor = Colors.yellow;
        break;
    }

    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(iconData, color: iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                // Dekorasi bintang untuk anak-anak
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, color: starColor, size: 20),
                    const SizedBox(width: 5),
                    Icon(Icons.star, color: starColor, size: 20),
                    const SizedBox(width: 5),
                    Icon(Icons.star, color: starColor, size: 20),
                  ],
                ),
                const SizedBox(width: 10),
                // Tombol close
                GestureDetector(
                  onTap: widget.onDismiss,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Widget notifikasi sukses dengan animasi Lottie di atas
class TopSuccessNotification extends StatefulWidget {
  final String nama;
  final VoidCallback onDismiss;

  const TopSuccessNotification({
    Key? key,
    required this.nama,
    required this.onDismiss,
  }) : super(key: key);

  @override
  State<TopSuccessNotification> createState() => _TopSuccessNotificationState();
}

class _TopSuccessNotificationState extends State<TopSuccessNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                // Animasi Lottie
                Container(
                  width: 60,
                  height: 60,
                  child: Lottie.asset(
                    'assets/animations/Success.json',
                    repeat: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Registrasi Berhasil!",
                        style: TextStyle(
                          color: Color(0xFF1B5E20),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Selamat datang, ${widget.nama}!",
                        style: const TextStyle(
                          color: Color(0xFF1B5E20),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                // Dekorasi bintang untuk anak-anak
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star,
                      color: Colors.yellow[600] ?? Colors.amber,
                      size: 20,
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.star,
                      color: Colors.yellow[600] ?? Colors.amber,
                      size: 20,
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.star,
                      color: Colors.yellow[600] ?? Colors.amber,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                // Tombol close
                GestureDetector(
                  onTap: widget.onDismiss,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
