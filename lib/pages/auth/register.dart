import 'dart:convert'; // Untuk jsonEncode
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:http/http.dart' as http; // Import http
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
  final TextEditingController _usernameController = TextEditingController(); // Input Baru
  final TextEditingController _passwordController = TextEditingController();

  // Variable untuk status loading
  bool _isLoading = false;

  // 2. Fungsi untuk mengirim data ke Backend Flask
  Future<void> _registerUser() async {
    // Validasi input kosong
    if (_namaController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Semua kolom (termasuk Username) harus diisi!")),
      );
      return;
    }

    setState(() {
      _isLoading = true; // Mulai loading
    });

    // Sesuaikan IP ini dengan IP komputer/VM tempat Flask berjalan
    // Jika pakai Emulator Android bawaan, biasanya: 10.0.2.2
    // Jika pakai HP fisik/Genymotion, pakai IP LAN: 192.168.56.91 (sesuai config DB kamu)
    String url = 'http://127.0.0.1:5000/register';

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nama_lengkap": _namaController.text,
          "email": _emailController.text,
          "username": _usernameController.text, // Sesuai backend
          "password": _passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        // SUKSES
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registrasi Berhasil! Halo ${data['nama_lengkap']}")),
        );

        // Pindah ke halaman Login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      } else {
        // ERROR DARI BACKEND (Misal: Email sudah ada)
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Gagal: ${data['message']}"),
              backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      // ERROR KONEKSI
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Terjadi kesalahan koneksi: $e"),
            backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false; // Berhenti loading
        });
      }
    }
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
      backgroundColor: Colors.lightBlue[50],
      body: Container(
        constraints: const BoxConstraints.expand(),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 255, 255, 255),
              Color.fromARGB(255, 255, 255, 255),
            ],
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
                    // Animasi Lottie dengan dekorasi
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 255, 255, 255)
                                .withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Lottie.asset(
                          'assets/animations/ecology.json',
                          height: 180,
                          repeat: true,
                        ),
                        const Positioned(
                          top: 10,
                          right: 20,
                          child: Icon(Icons.star, color: Colors.yellow, size: 30),
                        ),
                        const Positioned(
                          bottom: 15,
                          left: 15,
                          child: Icon(Icons.star, color: Colors.yellow, size: 25),
                        ),
                        const Positioned(
                          top: 30,
                          left: 25,
                          child: Icon(Icons.star, color: Colors.yellow, size: 20),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    Text(
                      "Daftar SmartWasteKids",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                        shadows: [
                          Shadow(
                            color: Colors.green.withOpacity(0.3),
                            offset: const Offset(2, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // --- INPUT NAMA ---
                    _buildInputContainer(
                      child: TextField(
                        controller: _namaController, // Pasang Controller
                        decoration: _buildInputDecoration("Nama Lengkap", Icons.person),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- INPUT EMAIL ---
                    _buildInputContainer(
                      child: TextField(
                        controller: _emailController, // Pasang Controller
                        keyboardType: TextInputType.emailAddress,
                        decoration: _buildInputDecoration("Email", Icons.email),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- INPUT USERNAME (BARU - WAJIB UTK BACKEND) ---
                    _buildInputContainer(
                      child: TextField(
                        controller: _usernameController, // Pasang Controller
                        decoration: _buildInputDecoration("Username", Icons.account_circle),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- INPUT PASSWORD ---
                    _buildInputContainer(
                      child: TextField(
                        controller: _passwordController, // Pasang Controller
                        obscureText: true,
                        decoration: _buildInputDecoration("Password", Icons.lock),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // --- TOMBOL REGISTER ---
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.3),
                            spreadRadius: 1,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null // Matikan tombol saat loading
                            : _registerUser, // Panggil fungsi API
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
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
                    
                    // PEMISAH ATAU (DIVIDER)
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: Colors.green.withOpacity(0.5),
                            thickness: 1,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            "ATAU",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: Colors.green.withOpacity(0.5),
                            thickness: 1,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // TOMBOL GOOGLE LOGIN (UI ONLY)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.grey.shade300),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          print("Tombol Google ditekan");
                        },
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
                            // Menggunakan Icon sementara jika gambar tidak load
                            const Icon(Icons.g_mobiledata, color: Colors.blue, size: 30),
                            const SizedBox(width: 12),
                            const Text(
                              "Masuk dengan Google",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Tombol kembali ke login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Sudah punya akun?",
                          style: TextStyle(
                            color: Colors.grey[700],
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
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            "Login",
                            style: TextStyle(
                              color: Colors.green[700],
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Dekorasi bawah
                    const Padding(
                      padding: EdgeInsets.only(bottom: 30),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.eco, color: Colors.green, size: 24),
                          SizedBox(width: 8),
                          Icon(Icons.eco, color: Colors.green, size: 24),
                          SizedBox(width: 8),
                          Icon(Icons.eco, color: Colors.green, size: 24),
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

  // --- WIDGET HELPER UNTUK MEMPERSINGKAT KODE UI ---
  
  // Widget Container Dekoratif
  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.green.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  // Widget Style Input
  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.green[700]),
      border: InputBorder.none,
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 15, right: 10),
        child: Icon(
          icon,
          color: Colors.green[600],
          size: 24,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 20,
        horizontal: 20,
      ),
    );
  }
}