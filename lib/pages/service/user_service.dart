// // services/user_service.dart
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:convert';
// import '../models/user_model.dart';

// class UserService {
//   static final UserService _instance = UserService._internal();
//   factory UserService() => _instance;
//   UserService._internal();

//   UserModel? _currentUser;
//   static const String _userKey = 'current_user';

//   // Mendapatkan user yang sedang login
//   UserModel? getCurrentUser() {
//     return _currentUser;
//   }

//   // Menyimpan data user ke SharedPreferences
//   Future<void> saveUser(UserModel user) async {
//     _currentUser = user;
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_userKey, jsonEncode(user.toJson()));
//   }

//   // Memuat data user dari SharedPreferences
//   Future<UserModel?> loadUser() async {
//     final prefs = await SharedPreferences.getInstance();
//     final userJson = prefs.getString(_userKey);
    
//     if (userJson != null) {
//       _currentUser = UserModel.fromJson(jsonDecode(userJson));
//       return _currentUser;
//     }
//     return null;
//   }

//   // Update data user
//   Future<void> updateUser(UserModel updatedUser) async {
//     await saveUser(updatedUser);
//   }

//   // Logout user
//   Future<void> logout() async {
//     _currentUser = null;
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_userKey);
//   }

//   // Login user (simulasi)
//   Future<UserModel?> login(String email, String password) async {
//     // Di aplikasi nyata, ini akan memanggil API untuk autentikasi
//     // Untuk contoh ini, kita akan membuat user dummy jika belum ada
    
//     // Cek apakah user sudah ada di local storage
//     final existingUser = await loadUser();
//     if (existingUser != null && existingUser.email == email) {
//       _currentUser = existingUser;
//       return existingUser;
//     }
    
//     // Jika tidak ada, buat user baru dengan data dummy
//     if (email == "anak@smartwaste.com") {
//       final newUser = UserModel(
//         id: DateTime.now().millisecondsSinceEpoch.toString(),
//         name: "Anak Hebat",
//         email: email,
//         level: "Eco Warrior",
//         joinDate: "Januari 2023",
//         profileCompletion: 75,
//         totalPoints: 1250,
//         badges: ["Pemula", "Pecinta Lingkungan", "Detektor Sampah"],
//       );
      
//       await saveUser(newUser);
//       return newUser;
//     }
    
//     return null;
//   }
// }