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
    clientId: '775555245380-jmplaqurqk3dc7jaukpudpup38ifh2v4.apps.googleusercontent.com',
    scopes: [
      'email',
      'https://www.googleapis.com/auth/userinfo.profile',
    ],
  );

  // URL Backend
  String baseUrl = 'http://127.0.0.1:5001';

  // --- FUNGSI 1: REGISTER MANUAL (FORM) ---
  Future<void> _registerUser() async {
    if (_namaController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua kolom (termasuk Username) harus diisi!")),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registrasi Berhasil! Halo ${data['nama_lengkap']}")),
        );

        // Pindah ke halaman Login setelah register manual
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal: ${data['message']}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan koneksi: $e"), backgroundColor: Colors.red),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Berhasil Masuk! Halo ${data['data']['nama_lengkap']}"),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Homepage()),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? "Gagal Google Sign-In"), backgroundColor: Colors.red),
        );
        _googleSignIn.disconnect();
      }
    } catch (error) {
      if (!mounted) return;
      print("Error Google: $error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $error"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
            colors: [Colors.white, Colors.white],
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
                          width: 200, height: 200,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Lottie.asset('assets/animations/ecology.json', height: 180, repeat: true),
                        const Positioned(top: 10, right: 20, child: Icon(Icons.star, color: Colors.yellow, size: 30)),
                        const Positioned(bottom: 15, left: 15, child: Icon(Icons.star, color: Colors.yellow, size: 25)),
                        const Positioned(top: 30, left: 25, child: Icon(Icons.star, color: Colors.yellow, size: 20)),
                      ],
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "Daftar SmartWasteKids",
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                    const SizedBox(height: 40),

                    // --- INPUT FORM (SAMA SEPERTI SEBELUMNYA) ---
                    _buildInputContainer(
                      child: TextField(
                        controller: _namaController,
                        decoration: _buildInputDecoration("Nama Lengkap", Icons.person),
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
                        decoration: _buildInputDecoration("Username", Icons.account_circle),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInputContainer(
                      child: TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: _buildInputDecoration("Password", Icons.lock),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // --- TOMBOL REGISTER MANUAL ---
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _registerUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("Register", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- DIVIDER ATAU ---
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.green.withOpacity(0.5))),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text("ATAU", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold))),
                        Expanded(child: Divider(color: Colors.green.withOpacity(0.5))),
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
                        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
                      ),
                      child: ElevatedButton(
                        // PANGGIL FUNGSI GOOGLE REGISTER
                        onPressed: _isLoading ? null : _handleGoogleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.grey[800],
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                             Icon(Icons.g_mobiledata, color: Colors.blue, size: 30),
                             SizedBox(width: 12),
                             Text(
                              "Daftar dengan Google",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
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
                        Text("Sudah punya akun?", style: TextStyle(color: Colors.grey[700], fontSize: 16)),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                          },
                          child: Text("Login", style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold, fontSize: 18)),
                        ),
                      ],
                    ),
                    const Spacer(),
                    
                    // Footer
                    const Padding(
                      padding: EdgeInsets.only(bottom: 30),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.eco, color: Colors.green, size: 24), SizedBox(width: 8),
                          Icon(Icons.eco, color: Colors.green, size: 24), SizedBox(width: 8),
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

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.1), spreadRadius: 1, blurRadius: 5, offset: const Offset(0, 3))],
      ),
      child: child,
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.green[700]),
      border: InputBorder.none,
      prefixIcon: Padding(padding: const EdgeInsets.only(left: 15, right: 10), child: Icon(icon, color: Colors.green[600], size: 24)),
      contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
    );
  }
}