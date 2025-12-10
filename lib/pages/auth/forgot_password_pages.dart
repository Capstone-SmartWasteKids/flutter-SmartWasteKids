import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// import 'package:lottie/lottie.dart'; 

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
  bool _otpSent = false; // Status apakah OTP sudah dikirim

  // Fungsi Request OTP ke Backend
  Future<void> _handleGetOtp() async {
    if (_emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Isi email terlebih dahulu!")));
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
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(data['message']),
            backgroundColor: Colors.green,
          ));
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(data['message'] ?? "Gagal mengirim OTP"),
            backgroundColor: Colors.red,
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoadingOtp = false);
    }
  }

  // Fungsi Pindah ke Halaman 2
  void _goToNextPage() {
    if (_emailController.text.isEmpty || _otpController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Email dan OTP harus diisi!"),
        backgroundColor: Colors.orange,
      ));
      return;
    }

    // Kirim Email dan OTP ke halaman selanjutnya untuk diverifikasi
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NewPasswordPage(
          email: _emailController.text,
          otpCode: _otpController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reset Password (1/2)"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Bisa ganti dengan Lottie atau Icon
            const Icon(Icons.lock_reset, size: 80, color: Colors.green), 
            const SizedBox(height: 20),
            const Text(
              "Verifikasi Akun",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 30),

            // INPUT EMAIL
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: "Masukkan Email Terdaftar",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                prefixIcon: const Icon(Icons.email, color: Colors.green),
              ),
            ),
            const SizedBox(height: 20),

            // INPUT OTP DENGAN TOMBOL "GET OTP"
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Masukkan Kode OTP",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                prefixIcon: const Icon(Icons.security, color: Colors.green),
                // --- TOMBOL GET OTP DI DALAM TEXTFIELD ---
                suffixIcon: TextButton(
                  onPressed: _isLoadingOtp ? null : _handleGetOtp,
                  child: _isLoadingOtp
                      ? const SizedBox(
                          width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(
                          _otpSent ? "Kirim Ulang" : "Get OTP",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // TOMBOL NEXT
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _goToNextPage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text("Selanjutnya", style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================
// HALAMAN 2: BUAT PASSWORD BARU
// =========================================================
class NewPasswordPage extends StatefulWidget {
  final String email;
  final String otpCode;

  const NewPasswordPage({super.key, required this.email, required this.otpCode});

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> _submitNewPassword() async {
    // Validasi Password
    if (_passController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Password baru tidak boleh kosong")));
      return;
    }
    if (_passController.text != _confirmPassController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Konfirmasi password tidak cocok!")));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Panggil Backend Verify & Update Password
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
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Password berhasil diubah! Silakan Login."),
            backgroundColor: Colors.green,
          ));
          // Kembali ke Halaman Login (Hapus semua history route)
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(data['message'] ?? "Gagal mengubah password"),
            backgroundColor: Colors.red,
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reset Password (2/2)"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.lock, size: 80, color: Colors.green),
            const SizedBox(height: 20),
            const Text(
              "Buat Password Baru",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 30),

            // INPUT PASSWORD BARU
            TextField(
              controller: _passController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Password Baru",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                prefixIcon: const Icon(Icons.vpn_key, color: Colors.green),
              ),
            ),
            const SizedBox(height: 20),

            // INPUT KONFIRMASI PASSWORD
            TextField(
              controller: _confirmPassController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Ulangi Password Baru",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                prefixIcon: const Icon(Icons.vpn_key_outlined, color: Colors.green),
              ),
            ),
            const SizedBox(height: 40),

            // TOMBOL SIMPAN
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitNewPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Simpan Password", style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}