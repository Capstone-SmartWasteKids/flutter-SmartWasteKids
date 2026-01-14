// lib/pages/home/home_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartwaste/pages/home/dashboard_page.dart';
import 'package:smartwaste/pages/home/leaderboard_page.dart';
import 'package:smartwaste/pages/home/education_page.dart';
import 'package:smartwaste/pages/home/profile_page.dart';
import 'package:smartwaste/providers/achievement_provider.dart';
import 'package:smartwaste/providers/education_provider.dart';
import 'package:smartwaste/providers/leaderboard_provider.dart';
import 'package:smartwaste/providers/user_provider.dart';
import 'package:smartwaste/theme/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardPage(),
    const LeaderboardPage(),
    const EducationPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchInitialData();
    });
  }

  void _fetchInitialData() {
    final userProvider = context.read<UserProvider>();
    final leaderboardProvider = context.read<LeaderboardProvider>();
    final achievementProvider = context.read<AchievementProvider>();
    final educationProvider = context.read<EducationProvider>();

    userProvider.fetchProfile(context);
    userProvider.fetchActivities(context);
    leaderboardProvider.fetchLeaderboard(context);
    leaderboardProvider.fetchUserLevel(context);
    achievementProvider.fetchAllAchievements();
    educationProvider.fetchContents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. Gunakan Stack untuk menempatkan gradien di belakang semua konten
      body: Stack(
        children: [
          // Latar belakang gradien hijau tua
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0D3D0D), // Very dark green
                  Color(0xFF1A5C1A), // Dark green
                  Color(0xFF2E7D32), // Medium dark green
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Elemen dekoratif (opsional, tapi konsisten dengan halaman lain)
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

          // Konten utama (IndexedStack dan BottomNavigationBar)
          Column(
            children: [
              // Area untuk halaman yang dipilih
              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: _pages,
                ),
              ),
              // 2. BottomNavigationBar dengan kustomisasi tema
              Container(
                decoration: BoxDecoration(
                  color: Colors.black
                      .withValues(alpha: 0.2), // Background semi-transparan
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  currentIndex: _currentIndex,
                  backgroundColor:
                      Colors.transparent, // Membuat backgroundnya transparan
                  elevation: 0, // Menghilangkan bayangan
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  selectedItemColor: Colors.white,
                  unselectedItemColor: Colors.white.withValues(alpha: 0.6),
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined),
                      activeIcon: Icon(Icons.home),
                      label: 'Beranda',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.leaderboard_outlined),
                      activeIcon: Icon(Icons.leaderboard),
                      label: 'Peringkat',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.menu_book_outlined),
                      activeIcon: Icon(Icons.menu_book),
                      label: 'Edukasi',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person_outline),
                      activeIcon: Icon(Icons.person),
                      label: 'Profil',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


// // lib/pages/home/home_page.dart

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:smartwaste/pages/education/education_page.dart';
// import 'package:smartwaste/pages/profile/profile_page.dart';
// import 'package:smartwaste/pages/chatbot/chatbot_page.dart';
// import 'package:smartwaste/providers/achievement_provider.dart';
// import 'package:smartwaste/providers/education_provider.dart';
// import 'package:smartwaste/providers/leaderboard_provider.dart';
// import 'package:smartwaste/providers/user_provider.dart';
// import 'package:smartwaste/providers/waste_provider.dart';
// import 'package:smartwaste/theme/app_theme.dart';
// import 'package:smartwaste/widgets/components/user_profile_header.dart';
// import 'package:smartwaste/widgets/components/waste_category_card.dart';
// import 'package:smartwaste/widgets/common/custom_button.dart';

// // 1. Tambahkan mixin untuk menjaga state tetap hidup
// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   HomePageState createState() => HomePageState();
// }

// // 2. Gunakan mixin AutomaticKeepAliveClientMixin
// class HomePageState extends State<HomePage> with AutomaticKeepAliveClientMixin<HomePage> {
//   // 3. Tambahkan variabel untuk melacak view mana yang terakhir dimuat
//   _HomeView? _lastView;
//   bool _isInitialFetchComplete = false;

//   @override
//   bool get wantKeepAlive => true; // Pertahankan state saat berpindah tab

//   @override
//   void initState() {
//     super.initState();
//     // 4. Lakukan fetch awal hanya sekali
//     _fetchInitialData();
//   }

//   // 5. Perbarui metode fetch untuk lebih cerdas
//   Future<void> _fetchInitialData() async {
//     if (!_isInitialFetchComplete) {
//       _isInitialFetchComplete = true;
//       print('HomePage: Melakukan fetch data awal...');
//       await _fetchAllData();
//     }
//   }

//   Future<void> _fetchAllData() async {
//     try {
//       final userProvider = context.read<UserProvider>();
//       final wasteProvider = context.read<WasteProvider>();
//       final leaderboardProvider = context.read<LeaderboardProvider>();
//       final achievementProvider = context.read<AchievementProvider>();
//       final educationProvider = context.read<EducationProvider>();

//       // Jalankan semua fetch secara paralel untuk lebih cepat
//       await Future.wait([
//         userProvider.fetchProfile(context),
//         userProvider.fetchActivities(context),
//         wasteProvider.fetchCategories(),
//         leaderboardProvider.fetchLeaderboard(context),
//         leaderboardProvider.fetchUserLevel(context),
//         achievementProvider.fetchAllAchievements(),
//         educationProvider.fetchContents(),
//       ]);
//       print('HomePage: Semua data berhasil di-fetch.');
//     } catch (e) {
//       print('HomePage: Error saat fetch data: $e');
//       // Opsional: Tampilkan pesan error ke pengguna
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Gagal memuat data terbaru. Coba segarkan halaman.'),
//             backgroundColor: Theme.of(context).colorScheme.error,
//           ),
//         );
//       }
//     }
//   }

//   void _navigateToChatbot() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => const ChatbotPage(),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(context); // Penting untuk mixin
//     final theme = Theme.of(context);
//     final colorScheme = theme.colorScheme;

//     return Scaffold(
//       body: Stack(
//         children: [
//           // Background gradien
//           Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   colorScheme.primary,
//                   colorScheme.primaryContainer,
//                 ],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//             ),
//           ),
//           // Elemen dekoratif
//           Positioned(
//             top: -100,
//             right: -100,
//             child: Container(
//               width: 300,
//               height: 300,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.white.withValues(alpha: 0.05),
//               ),
//             ),
//           ),
//           Positioned(
//             bottom: -50,
//             left: -100,
//             child: Container(
//               width: 200,
//               height: 200,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.white.withValues(alpha: 0.05),
//               ),
//             ),
//           ),

//           // Konten utama
//           SafeArea(
//             child: _buildCurrentView(),
//           ),
//         ],
//       ),
//       bottomNavigationBar: _buildBottomNavigationBar(context),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _navigateToChatbot,
//         backgroundColor: colorScheme.secondary,
//         child: const Icon(
//           Icons.question_answer,
//           color: Colors.white,
//         ),
//       ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
//     );
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // 6. Fetch data ulang saat dependensi berubah (misalnya, pengguna keluar dan login kembali)
//     print('HomePage: didChangeDependencies dipanggil. Merefresh data.');
//     _fetchInitialData();
//   }

//   Widget _buildBottomNavigationBar(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.black.withValues(alpha: 0.2),
//         borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(20),
//           topRight: Radius.circular(20),
//         ),
//       ),
//       child: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         currentIndex: _currentView.index,
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         onTap: (index) {
//           setState(() {
//             _lastView = _currentView; // Simpan view terakhir
//             _currentView = _HomeView.values[index];
//           });
//         },
//         selectedItemColor: Colors.white,
//         unselectedItemColor: Colors.white.withValues(alpha: 0.6),
//         items: const [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.home_outlined),
//             activeIcon: Icon(Icons.home),
//             label: 'Beranda',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.leaderboard_outlined),
//             activeIcon: Icon(Icons.leaderboard),
//             label: 'Peringkat',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.menu_book_outlined),
//             activeIcon: Icon(Icons.menu_book),
//             label: 'Edukasi',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.person_outline),
//             activeIcon: Icon(Icons.person),
//             label: 'Profil',
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCurrentView() {
//     // 7. Tampilkan indikator loading hanya saat fetch data awal
//     if (!_isInitialFetchComplete) {
//       return const Center(
//         child: CircularProgressIndicator(
//           valueColor: Colors.white,
//         ),
//       );
//     }
    
//     // 8. Tampilkan view yang sesuai
//     switch (_currentView) {
//       case _HomeView.dashboard:
//         return _buildDashboardView();
//       case _HomeView.leaderboard:
//         return _buildLeaderboardView();
//       case _HomeView.education:
//         return _buildEducationView();
//       case _HomeView.profile:
//         return _buildProfileView();
//     }
//   }

//   // --- Widget untuk setiap view (tetap sama) ---
//   Widget _buildDashboardView() {
//     return RefreshIndicator(
//       onRefresh: () async {
//         print('HomePage: Dashboard view di-refresh. Memuat ulang data...');
//         await _fetchAllData();
//       },
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.only(bottom: 24.0),
//         child: Column(
//           children: [
//             Consumer<UserProvider>(
//               builder: (context, userProvider) {
//                 if (userProvider.profile != null) {
//                   return UserProfileHeader(
//                     username: userProvider.profile!.displayName,
//                     email: userProvider.profile!.email,
//                     profileImageUrl: userProvider.profile!.profileImageUrl,
//                     userPoints: userProvider.profile!.points,
//                     userLevel: userProvider.profile!.levelId,
//                   );
//                 }
//                 return const SizedBox(height: 200); // Placeholder
//               },
//             ),
//             const SizedBox(height: 24),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16.0),
//               child: Text(
//                 'Aksi Cepat',
//                 style: AppTextStyles.headline6,
//               ),
//             ),
//             const SizedBox(height: 16),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16.0),
//               child: Consumer<WasteProvider>(
//                 builder: (context, wasteProvider) {
//                   return GridView.count(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     crossAxisCount: 2,
//                     mainAxisSpacing: 16,
//                     crossAxisSpacing: 16,
//                     childAspectRatio: 1.2,
//                     children: [
//                       _buildQuickAction(
//                         context: context,
//                         icon: Icons.camera_alt,
//                         label: 'Scan Sampah',
//                         onTap: () {
//                           // TODO: Navigasi ke halaman scan
//                         },
//                       ),
//                       _buildQuickAction(
//                         context: context,
//                         icon: Icons.history,
//                         label: 'Riwayat Saya',
//                         onTap: () {
//                           // TODO: Navigasi ke halaman riwayat
//                         },
//                       ),
//                       _buildQuickAction(
//                         context: context,
//                         icon: Icons.emoji_events,
//                         label: 'Pencapaian',
//                         onTap: () {
//                           // TODO: Navigasi ke halaman pencapaian
//                         },
//                       ),
//                       _buildQuickAction(
//                         context: context,
//                         icon: Icons.category,
//                         label: 'Kategori',
//                         onTap: () {
//                           setState(() {
//                             _currentView = _HomeView.education;
//                           });
//                         },
//                       ),
//                     ],
//                   );
//                 },
//               ),
//             ),
//             const SizedBox(height: 24),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16.0),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Kategori Sampah',
//                     style: AppTextStyles.headline6,
//                   ),
//                   TextButton(
//                     onPressed: () {
//                       setState(() {
//                         _currentView = _HomeView.education;
//                       });
//                     },
//                     child: const Text('Lihat Semua'),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//             Consumer<WasteProvider>(
//               builder: (context, wasteProvider) {
//                 return SizedBox(
//                   height: 150,
//                   child: ListView.builder(
//                     scrollDirection: Axis.horizontal,
//                     padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                     itemCount: wasteProvider.categories.take(5).length,
//                     itemBuilder: (context, index) {
//                       final category = wasteProvider.categories[index];
//                       return Padding(
//                         padding: const EdgeInsets.only(right: 16.0),
//                         child: WasteCategoryCard(
//                           name: category.name,
//                           imageUrl: category.imageUrl ?? '',
//                           itemCount: category.itemCount,
//                           onTap: () {
//                             // TODO: Aksi ketika kartu ditekan
//                           },
//                         ),
//                       );
//                     },
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLeaderboardView() {
//     return Consumer<LeaderboardProvider>(
//       builder: (context, provider) {
//         if (provider.isLoading && provider.leaderboard.isEmpty) {
//           return const Center(child: CircularProgressIndicator(color: Colors.white));
//         }
//         return RefreshIndicator(
//           onRefresh: () => provider.fetchLeaderboard(context),
//           child: ListView.builder(
//             itemCount: provider.leaderboard.length,
//             itemBuilder: (context, index) {
//               final entry = provider.leaderboard[index];
//               return Card(
//                 margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//                 child: ListTile(
//                   leading: CircleAvatar(
//                     backgroundColor: Theme.of(context).colorScheme.primary,
//                     child: Text(
//                       '${entry.rank}',
//                       style: AppTextStyles.button.copyWith(fontSize: 18),
//                     ),
//                   ),
//                   title: Text(entry.user.displayName),
//                   subtitle: Text('Level ${entry.user.levelId}'),
//                   trailing: Text(
//                     '${entry.totalPoints} Poin',
//                     style: AppTextStyles.headline6.copyWith(
//                       color: Theme.of(context).colorScheme.primary,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildEducationView() {
//     return Consumer<EducationProvider>(
//       builder: (context, provider) {
//         if (provider.isLoading && provider.contents.isEmpty) {
//           return const Center(child: CircularProgressIndicator(color: Colors.white));
//         }
//         return RefreshIndicator(
//           onRefresh: () => provider.fetchContents(),
//           child: ListView.builder(
//             padding: const EdgeInsets.all(16),
//             itemCount: provider.contents.length,
//             itemBuilder: (context, index) {
//               final content = provider.contents[index];
//               return Card(
//                 margin: const EdgeInsets.only(bottom: 16),
//                 elevation: 3,
//                 child: ListTile(
//                   contentPadding: const EdgeInsets.all(16),
//                   leading: Icon(Icons.menu_book, color: Theme.of(context).colorScheme.primary),
//                   title: Text(
//                     content.title,
//                     style: AppTextStyles.headline6.copyWith(fontSize: 16),
//                   ),
//                   subtitle: Text(
//                     content.category,
//                     style: AppTextStyles.bodyText2,
//                   ),
//                   onTap: () {
//                     // TODO: Navigasi ke detail edukasi
//                   },
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildProfileView() {
//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           Consumer<UserProvider>(
//             builder: (context, userProvider) {
//               if (userProvider.profile != null) {
//                 return UserProfileHeader(
//                   username: userProvider.profile!.displayName,
//                   email: userProvider.profile!.email,
//                   profileImageUrl: userProvider.profile!.profileImageUrl,
//                   userPoints: userProvider.profile!.points,
//                   userLevel: userProvider.profile!.levelId,
//                 );
//               }
//               return const SizedBox(height: 200);
//             },
//           ),
//           const SizedBox(height: 24),
//           // ... Widget lainnya (menu opsi, tombol logout, dll.)
//           // Anda bisa menyalin sisanya dari ProfilePage.dart di sini
//           // ...
//         ],
//       ),
//     );
//   }

//   Widget _buildQuickAction({
//     required BuildContext context,
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(16),
//       child: Container(
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: Theme.of(context).colorScheme.surface,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
//             const SizedBox(height: 12),
//             Text(label, style: AppTextStyles.bodyText2, textAlign: TextAlign.center),
//           ],
//         ),
//       ),
//     );
//   }
// }