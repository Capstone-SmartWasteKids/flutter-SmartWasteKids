import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import '../home/homepage.dart';
import 'register.dart';
import 'forgot_password_pages.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  // 1. Inisialisasi Google Sign In (KHUSUS WEB: WAJIB ADA clientId)
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // GANTI STRING DI BAWAH INI DENGAN CLIENT ID DARI GOOGLE CLOUD CONSOLE
    clientId:
        '775555245380-jmplaqurqk3dc7jaukpudpup38ifh2v4.apps.googleusercontent.com',
    scopes: ['email', 'https://www.googleapis.com/auth/userinfo.profile'],
  );

  // URL Backend (Untuk Web di Chrome, gunakan localhost atau 127.0.0.1)
  String baseUrl = 'http://127.0.0.1:5001';

  // --- FUNGSI 1: LOGIN BIASA (USERNAME & PASSWORD) ---
  Future<void> _loginUser() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Username dan Password harus diisi!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": _usernameController.text,
          "password": _passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        _onLoginSuccess(data['nama_lengkap']);
      } else {
        _showError(data['message'] ?? "Login Gagal");
      }
    } catch (e) {
      _showError("Gagal terhubung ke server: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- FUNGSI 2: LOGIN DENGAN GOOGLE (WEB FIXED) ---
  Future<void> _handleGoogleLogin() async {
    try {
      // A. Trigger Popup Google (Akan muncul jendela baru di Chrome)
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      // Jika user menutup popup tanpa login
      if (googleUser == null) return;

      setState(() => _isLoading = true);

      // B. Kirim data Google ke Backend Flask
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

      // C. Cek Respon Backend
      if (response.statusCode == 200 || response.statusCode == 201) {
        String namaUser = data['data']['nama_lengkap'];
        _onLoginSuccess(namaUser);
      } else {
        _showError(data['message'] ?? "Google Login Gagal di Server");
        _googleSignIn.disconnect();
      }
    } catch (error) {
      print("Error Detail: $error"); // Untuk debug di Console browser (F12)
      _showError("Error Google Sign-In: $error");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Helper: Jika Login Sukses
  void _onLoginSuccess(String nama) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Login Berhasil! Selamat datang, $nama"),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Homepage()),
    );
  }

  // Helper: Tampilkan Error
  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        constraints: const BoxConstraints.expand(),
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
                            color: Colors.white.withOpacity(0.1),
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
                          child: Icon(
                            Icons.star,
                            color: Colors.yellow,
                            size: 30,
                          ),
                        ),
                        const Positioned(
                          bottom: 15,
                          left: 15,
                          child: Icon(
                            Icons.star,
                            color: Colors.yellow,
                            size: 25,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "SmartWasteKids",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 50),

                    // --- INPUT USERNAME ---
                    _buildInputContainer(
                      child: TextField(
                        controller: _usernameController,
                        decoration: _buildInputDecoration(
                          "Username",
                          Icons.person,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- INPUT PASSWORD ---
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

                    // --- TAMBAHAN: TOMBOL LUPA PASSWORD ---
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          // Navigasi ke Halaman Reset Password Tahap 1
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RequestOtpPage(),
                            ),
                          );
                        },
                        child: Text(
                          "Lupa Password?",
                          style: TextStyle(
                            color: Colors.green[700],
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- TOMBOL LOGIN ---
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _loginUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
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
                                "Login",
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
                          child: Divider(color: Colors.green.withOpacity(0.5)),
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
                          child: Divider(color: Colors.green.withOpacity(0.5)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // --- TOMBOL GOOGLE LOGIN ---
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.grey.shade300),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleGoogleLogin,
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
                          children: const [
                            Icon(
                              Icons.g_mobiledata,
                              color: Colors.blue,
                              size: 30,
                            ),
                            SizedBox(width: 12),
                            Text(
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

                    const SizedBox(height: 20),

                    // --- TOMBOL KE REGISTER ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Belum punya akun?",
                          style: TextStyle(
                            color: Colors.grey[700],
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
                            "Register",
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

                    // Footer Icon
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

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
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

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.green[700]),
      border: InputBorder.none,
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 15, right: 10),
        child: Icon(icon, color: Colors.green[600], size: 24),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
    );
  }
}
