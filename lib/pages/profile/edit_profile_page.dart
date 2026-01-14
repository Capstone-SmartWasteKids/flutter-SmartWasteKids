// lib/pages/profile/edit_profile_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  EditProfilePageState createState() => EditProfilePageState();
}

class EditProfilePageState extends State<EditProfilePage> {
  // LOGIKA: Semua properti dan controller Anda dipertahankan
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaLengkapController;
  late TextEditingController _emailController;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // LOGIKA: Inisialisasi controller tetap sama
    final profile = context.read<UserProvider>().profile;
    _namaLengkapController =
        TextEditingController(text: profile?.namaLengkap ?? '');
    _emailController = TextEditingController(text: profile?.email ?? '');
  }

  @override
  void dispose() {
    // LOGIKA: Dispose controller tetap sama
    _namaLengkapController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // LOGIKA: Fungsi untuk memilih gambar tetap sama
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  // LOGIKA: Fungsi untuk menyimpan profil tetap sama
  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final userData = {
        'nama_lengkap': _namaLengkapController.text.trim(),
        'email': _emailController.text.trim(),
      };

      try {
        await context
            .read<UserProvider>()
            .updateProfile(context, userData: userData);
        // TODO: Unggah foto jika _imageFile tidak null
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profil berhasil diperbarui!'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui profil: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // UI: Gunakan Scaffold dengan Stack untuk background gradien
    return Scaffold(
      body: Stack(
        children: [
          // UI: Latar belakang gradien hijau tua
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0D3D0D),
                  Color(0xFF1A5C1A),
                  Color(0xFF2E7D32),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // UI: Elemen dekoratif
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),

          // UI: Tombol kembali di pojok kiri atas
          SafeArea(
            child: Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Konten Utama
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(
                        height: 60), // Beri ruang untuk tombol kembali

                    // UI: Avatar untuk mengubah foto profil
                    GestureDetector(
                      onTap: _pickImage, // LOGIKA: Fungsi tetap sama
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 70,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            backgroundImage: _imageFile != null
                                ? FileImage(_imageFile!) as ImageProvider
                                : (context
                                            .read<UserProvider>()
                                            .profile
                                            ?.profileImageUrl !=
                                        null
                                    ? NetworkImage(context
                                        .read<UserProvider>()
                                        .profile!
                                        .profileImageUrl!)
                                    : null),
                            child: _imageFile == null &&
                                    context
                                            .read<UserProvider>()
                                            .profile
                                            ?.profileImageUrl ==
                                        null
                                ? const Icon(Icons.person,
                                    size: 50, color: Colors.white)
                                : null,
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: const Color(0xFF1A5C1A), width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Color(0xFF1A5C1A),
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // UI: Judul halaman
                    Text(
                      'Edit Profil',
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
                    const SizedBox(height: 40),

                    // UI: Form field dengan desain baru
                    TextFormField(
                      controller: _namaLengkapController,
                      // LOGIKA: Validator tetap sama
                      validator: (value) => value!.trim().isEmpty
                          ? 'Nama tidak boleh kosong'
                          : null,
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                      cursorColor: Colors.white,
                      decoration: _buildInputDecoration(
                          'Nama Lengkap', Icons.person_outline_rounded),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      // LOGIKA: Validator tetap sama
                      validator: (value) {
                        if (value!.trim().isEmpty)
                          return 'Email tidak boleh kosong';
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(value)) {
                          return 'Format email tidak valid';
                        }
                        return null;
                      },
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                      cursorColor: Colors.white,
                      decoration:
                          _buildInputDecoration('Email', Icons.email_outlined),
                    ),
                    const SizedBox(height: 32),

                    // UI: Tombol simpan dengan desain baru
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        // LOGIKA: Fungsi dan state loading tetap sama
                        onPressed: _isLoading ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1A5C1A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Color(0xFF1A5C1A),
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'SIMPAN',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // UI: Fungsi helper untuk membuat input decoration yang konsisten
  InputDecoration _buildInputDecoration(String labelText, IconData prefixIcon) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.1),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
      prefixIconColor: Colors.white,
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
      labelText: labelText,
      prefixIcon: Icon(prefixIcon),
    );
  }
}
