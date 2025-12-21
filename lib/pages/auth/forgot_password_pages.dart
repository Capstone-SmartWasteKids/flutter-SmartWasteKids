import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';

// Ganti URL ini sesuai backend Anda
const String baseUrl = 'http://127.0.0.1:5001';

// =========================================================
// HALAMAN 1: INPUT EMAIL & OTP
// =========================================================
class RequestOtpPage extends StatefulWidget {
  const RequestOtpPage({super.key});

  @override
  State<RequestOtpPage> createState() => _RequestOtpPageState();
}

class _RequestOtpPageState extends State<RequestOtpPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  bool _isLoadingOtp = false; // Loading saat kirim OTP
  bool _isVerifying = false; // Loading saat verifikasi OTP
  bool _otpSent = false; // Status apakah OTP sudah dikirim

  // Fungsi Request OTP ke Backend
  Future<void> _handleGetOtp() async {
    if (_emailController.text.isEmpty) {
      _showTopNotification(
        title: "Oops!",
        message: "Isi email terlebih dahulu!",
        type: NotificationType.warning,
      );
      return;
    }

    setState(() => _isLoadingOtp = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/request-otp'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": _emailController.text}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() => _otpSent = true);
        _showTopNotification(
          title: "OTP Terkirim",
          message: data['message'] ?? "Periksa email Anda untuk kode OTP.",
          type: NotificationType.success,
        );
      } else if (response.statusCode == 404) {
        _showTopNotification(
          title: "Email Tidak Ditemukan",
          message:
              data['message'] ?? "Email yang Anda masukkan tidak terdaftar.",
          type: NotificationType.error,
        );
      } else {
        _showTopNotification(
          title: "Gagal Mengirim OTP",
          message: data['message'] ?? "Terjadi kesalahan, coba lagi nanti.",
          type: NotificationType.error,
        );
      }
    } catch (e) {
      _showTopNotification(
        title: "Koneksi Error",
        message: "Tidak dapat terhubung ke server. Periksa koneksi Anda.",
        type: NotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _isLoadingOtp = false);
    }
  }

  // Fungsi untuk VERIFIKASI OTP sebelum pindah halaman
  Future<void> _verifyOtpAndNavigate() async {
    setState(() => _isVerifying = true);

    try {
      // PERHATIKAN: Ini adalah endpoint baru yang perlu Anda buat di backend
      // Endpoint ini bertugas untuk memvalidasi kode OTP
      final response = await http.post(
        Uri.parse('$baseUrl/verify-otp'), // Endpoint verifikasi OTP
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": _emailController.text,
          "otp": _otpController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Jika OTP benar, navigasi ke halaman buat password baru
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NewPasswordPage(
              email: _emailController.text,
              otpCode: _otpController.text,
            ),
          ),
        );
      } else {
        // Jika OTP salah atau tidak valid, tampilkan pesan error
        _showTopNotification(
          title: "OTP Salah",
          message:
              data['message'] ??
              "Kode OTP yang Anda masukkan salah atau tidak valid.",
          type: NotificationType.error,
        );
      }
    } catch (e) {
      _showTopNotification(
        title: "Koneksi Error",
        message: "Tidak dapat terhubung ke server. Periksa koneksi Anda.",
        type: NotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  // Fungsi Pindah ke Halaman 2 (sekarang memanggil fungsi verifikasi)
  void _goToNextPage() {
    if (_emailController.text.isEmpty || _otpController.text.isEmpty) {
      _showTopNotification(
        title: "Data Tidak Lengkap",
        message: "Email dan OTP harus diisi!",
        type: NotificationType.warning,
      );
      return;
    }

    // Panggil fungsi verifikasi OTP
    _verifyOtpAndNavigate();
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
          padding: const EdgeInsets.all(20.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - 40,
            ),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ANIMASI LOTTIE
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
                        'assets/animations/forget-robot.json',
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
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    "Lupa Password",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Masukkan email dan kode OTP",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // INPUT EMAIL
                  _buildInputContainer(
                    child: TextField(
                      controller: _emailController,
                      decoration: _buildInputDecoration(
                        "Email Terdaftar",
                        Icons.email,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // INPUT OTP DENGAN TOMBOL "GET OTP"
                  _buildInputContainer(
                    child: TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Kode OTP",
                        labelStyle: TextStyle(color: Color(0xFF1B5E20)),
                        border: InputBorder.none,
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 15, right: 10),
                          child: Icon(
                            Icons.security,
                            color: Color(0xFF1B5E20),
                            size: 24,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                          horizontal: 20,
                        ),
                        // --- TOMBOL GET OTP DI DALAM TEXTFIELD ---
                        suffixIcon: TextButton(
                          onPressed: _isLoadingOtp ? null : _handleGetOtp,
                          child: _isLoadingOtp
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _otpSent ? "Kirim Ulang" : "Get OTP",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B5E20),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // TOMBOL NEXT (dengan indikator loading)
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
                      // Nonaktifkan tombol jika sedang memverifikasi
                      onPressed: _isVerifying ? null : _goToNextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow[600] ?? Colors.amber,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: _isVerifying
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Selanjutnya",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // KEMBALI KE LOGIN
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      "Kembali ke Login",
                      style: TextStyle(
                        color: Colors.yellow[600] ?? Colors.amber,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Footer Icon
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

// =========================================================
// HALAMAN 2: BUAT PASSWORD BARU (TIDAK ADA PERUBAHAN)
// =========================================================
class NewPasswordPage extends StatefulWidget {
  final String email;
  final String otpCode;

  const NewPasswordPage({
    super.key,
    required this.email,
    required this.otpCode,
  });

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> _submitNewPassword() async {
    if (_passController.text.isEmpty) {
      _showTopNotification(
        title: "Password Kosong",
        message: "Password baru tidak boleh kosong",
        type: NotificationType.warning,
      );
      return;
    }
    if (_passController.text != _confirmPassController.text) {
      _showTopNotification(
        title: "Password Tidak Cocok",
        message: "Konfirmasi password tidak cocok!",
        type: NotificationType.warning,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/verify-reset-password'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": widget.email,
          "otp": widget.otpCode,
          "new_password": _passController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        _showTopSuccessNotification();

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        });
      } else {
        _showTopNotification(
          title: "Gagal Mengubah Password",
          message: data['message'] ?? "Gagal mengubah password",
          type: NotificationType.error,
        );
      }
    } catch (e) {
      _showTopNotification(
        title: "Koneksi Error",
        message: "Error: $e",
        type: NotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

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

    Future.delayed(const Duration(seconds: 4), () {
      overlayEntry?.remove();
    });
  }

  void _showTopSuccessNotification() {
    if (!mounted) return;

    OverlayEntry? overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => TopSuccessNotification(
        onDismiss: () {
          overlayEntry?.remove();
        },
      ),
    );

    Overlay.of(context).insert(overlayEntry!);

    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry?.remove();
    });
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
          padding: const EdgeInsets.all(20.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - 40,
            ),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
                        'assets/animations/forget-robot.json',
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
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    "Buat Password Baru",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Email: ${widget.email}",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 40),

                  _buildInputContainer(
                    child: TextField(
                      controller: _passController,
                      obscureText: true,
                      decoration: _buildInputDecoration(
                        "Password Baru",
                        Icons.vpn_key,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildInputContainer(
                    child: TextField(
                      controller: _confirmPassController,
                      obscureText: true,
                      decoration: _buildInputDecoration(
                        "Ulangi Password Baru",
                        Icons.vpn_key_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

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
                      onPressed: _isSubmitting ? null : _submitNewPassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow[600] ?? Colors.amber,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: _isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Simpan Password",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      "Kembali",
                      style: TextStyle(
                        color: Colors.yellow[600] ?? Colors.amber,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const Spacer(),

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

// Enum dan Widget Notifikasi (TIDAK ADA PERUBAHAN)
enum NotificationType { success, error, warning }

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

class TopSuccessNotification extends StatefulWidget {
  final VoidCallback onDismiss;

  const TopSuccessNotification({Key? key, required this.onDismiss})
    : super(key: key);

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
                        "Password Berhasil Diubah!",
                        style: TextStyle(
                          color: Color(0xFF1B5E20),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Silakan login dengan password baru Anda",
                        style: TextStyle(
                          color: Color(0xFF1B5E20),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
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
