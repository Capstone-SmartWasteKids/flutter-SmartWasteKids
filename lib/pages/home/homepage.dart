import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../achivement/achievement_page.dart';
import '../detect/camera.dart';
import '../profile/profile_page.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _bounceController;
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;

  final List<Widget> _pages = [
    // 1. Dashboard
    DashboardPage(),
    // 2. Deskripsi / Edukasi
    DescriptionPage(),
    // 3. Deteksi
    CameraPage(),
    // 4. Point / Achievement
    const AchievementPage(),
    // 5. Profile
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
    _bounceController.repeat(reverse: true);

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    _glowController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _pulseController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      extendBody: true, // Allow body to extend behind navbar
      bottomNavigationBar: Container(
        height: 90,
        margin: EdgeInsets.only(bottom: 20, left: 20, right: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 15,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Tab 1: Dashboard
            _buildNavItem(
              index: 0,
              icon: Icons.home,
              label: "Beranda",
              isSelected: _currentIndex == 0,
            ),
            // Tab 2: Belajar
            _buildNavItem(
              index: 1,
              icon: Icons.book,
              label: "Belajar",
              isSelected: _currentIndex == 1,
            ),
            // Tab 3: Deteksi (Highlighted)
            _buildDetectionTab(),
            // Tab 4: Poin
            _buildNavItem(
              index: 3,
              icon: Icons.star,
              label: "Poin",
              isSelected: _currentIndex == 3,
            ),
            // Tab 5: Profil
            _buildNavItem(
              index: 4,
              icon: Icons.face,
              label: "Profil",
              isSelected: _currentIndex == 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetectionTab() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = 2;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: Listenable.merge([_pulseAnimation, _glowAnimation]),
            builder: (context, child) {
              return Transform.scale(
                scale: _currentIndex == 2 ? _pulseAnimation.value : 1.0,
                child: Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.yellow[600] ?? Colors.amber,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_currentIndex == 2)
                            ? (Colors.yellow.withOpacity(_glowAnimation.value))
                            : Colors.yellow.withOpacity(0.5),
                        spreadRadius: (_currentIndex == 2) ? 5 : 2,
                        blurRadius: (_currentIndex == 2) ? 15 : 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.camera_alt, color: Colors.white, size: 32),
                      if (_currentIndex == 2)
                        Positioned(
                          top: 5,
                          right: 5,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 5),
          Text(
            "Deteksi",
            style: TextStyle(
              color: _currentIndex == 2
                  ? (Colors.yellow[700] ?? Colors.amber)
                  : Colors.grey[600],
              fontWeight: _currentIndex == 2
                  ? FontWeight.bold
                  : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: AnimatedBuilder(
        animation: isSelected ? _bounceAnimation : _bounceAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: isSelected ? _bounceAnimation.value : 1.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.green[800] ?? Colors.green
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: isSelected
                        ? Colors.white
                        : Colors.green[800] ?? Colors.green,
                    size: 28,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.green[800] ?? Colors.green
                        : Colors.grey[600],
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ====================
// Dashboard Page
// ====================
class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});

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
          padding: const EdgeInsets.all(
            16,
          ).copyWith(bottom: 120), // Increased bottom padding
          child: Column(
            children: [
              // Header dengan animasi
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1B5E20), Color(0xFF388E3C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "Halo, Anak Hebat!",
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Container(
                              padding: EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.yellow[600] ?? Colors.amber,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.emoji_emotions,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          "Ayo jadi pahlawan lingkungan dengan SmartWasteKids!",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                        const SizedBox(height: 20),
                        Lottie.asset(
                          'assets/animations/waving-hand.json',
                          height: 150,
                          repeat: true,
                        ),
                      ],
                    ),
                  ),
                  // Dekorasi bintang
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

              // Kartu Point
              GestureDetector(
                onTap: () {
                  // Navigasi ke halaman achievement
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AchievementPage()),
                  );
                },
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Poinku",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                            SizedBox(height: 10),
                            Row(
                              children: [
                                Text(
                                  "80 Poin",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B5E20),
                                  ),
                                ),
                                SizedBox(width: 5),
                                Icon(
                                  Icons.arrow_forward,
                                  color: Color(0xFF1B5E20),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.yellow[600] ?? Colors.amber,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.star,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Kartu Aktivitas
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, 4, 44, 0),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.yellow[600] ?? Colors.amber,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.explore,
                            color: Color(0xFF1B5E20),
                            size: 24,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          "PETUALANGAN SERU",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.yellow[600] ?? Colors.amber,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildActivityCard(
                          context,
                          "Deteksi",
                          Icons.camera_alt,
                          Colors.yellow[600] ?? Colors.amber,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => CameraPage()),
                            );
                          },
                        ),
                        _buildActivityCard(
                          context,
                          "Belajar",
                          Icons.book,
                          Color.fromARGB(255, 255, 255, 255),
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DescriptionPage(),
                              ),
                            );
                          },
                        ),
                        _buildActivityCard(
                          context,
                          "Prestasi",
                          Icons.star,
                          Color.fromARGB(255, 255, 255, 255),
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AchievementPage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Tips Kartu
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.yellow[600] ?? Colors.amber,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.lightbulb,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          "Tips Menjaga Bumi",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Text(
                      "Pisahkan sampah organik dan anorganik sebelum membuangnya ke tempat sampah!",
                      style: TextStyle(fontSize: 18, color: Color(0xFF1B5E20)),
                    ),
                  ],
                ),
              ),

              // Extra space at the bottom
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Function() onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        curve: Curves.elasticOut,
        child: Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.5), width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 40),
              SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ====================
// Description Page
// ====================
class DescriptionPage extends StatelessWidget {
  DescriptionPage({super.key});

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
          padding: const EdgeInsets.all(
            16,
          ).copyWith(bottom: 120), // Increased bottom padding
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Yuk Belajar Tentang Sampah!",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                        SizedBox(width: 10),
                        Container(
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.yellow[600] ?? Colors.amber,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.school,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Lottie.asset(
                      'assets/animations/Learning.json',
                      height: 150,
                      repeat: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Educational Box 1
              GestureDetector(
                onTap: () {
                  // Tampilkan dialog atau navigasi ke detail
                  _showInfoDialog(
                    context,
                    "Apa itu Sampah? 🤔",
                    "Sampah adalah sisa barang yang sudah tidak digunakan. Ada sampah organik dan anorganik. "
                        "Sampah organik berasal dari makhluk hidup seperti daun, sisa makanan, dan kertas. "
                        "Sampah anorganik berasal dari benda tak hidup seperti plastik, logam, dan kaca.",
                  );
                },
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Color(0xFF1B5E20).withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.help_outline,
                                color: Color(0xFF1B5E20),
                                size: 35,
                              ),
                            ),
                            SizedBox(width: 15),
                            Text(
                              "Apa itu Sampah? 🤔",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          "Sampah adalah sisa barang yang sudah tidak digunakan. Ada sampah organik dan anorganik.",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              "Pelajari lebih lanjut",
                              style: TextStyle(
                                color: Color(0xFF1B5E20),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward,
                              color: Color(0xFF1B5E20),
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Educational Box 2
              GestureDetector(
                onTap: () {
                  // Tampilkan dialog atau navigasi ke detail
                  _showInfoDialog(
                    context,
                    "Yuk Daur Ulang! ♻️",
                    "Daur ulang adalah proses mengubah bahan bekas menjadi bahan baru. "
                        "Contoh: Botol plastik bisa dijadikan tempat pensil atau vas bunga. "
                        "Kertas bekas bisa dijadikan kerajinan tangan. "
                        "Dengan mendaur ulang, kita bisa mengurangi sampah dan menyelamatkan bumi!",
                  );
                },
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: (Colors.yellow[600] ?? Colors.amber)
                                    .withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.recycling,
                                color: Colors.yellow[700] ?? Colors.amber,
                                size: 35,
                              ),
                            ),
                            SizedBox(width: 15),
                            Text(
                              "Yuk Daur Ulang! ♻️",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          "Contoh: Botol plastik bisa dijadikan tempat pensil atau vas bunga.",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              "Pelajari lebih lanjut",
                              style: TextStyle(
                                color: Color(0xFF1B5E20),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward,
                              color: Color(0xFF1B5E20),
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Educational Box 3
              GestureDetector(
                onTap: () {
                  // Tampilkan dialog atau navigasi ke detail
                  _showInfoDialog(
                    context,
                    "Jenis-jenis Sampah 🗂️",
                    "1. Sampah Organik: Sampah yang berasal dari makhluk hidup dan dapat terurai secara alami. "
                        "Contoh: sisa makanan, daun, ranting, kertas.\n\n"
                        "2. Sampah Anorganik: Sampah yang berasal dari benda tak hidup dan sulit terurai. "
                        "Contoh: plastik, logam, kaca, kaleng.\n\n"
                        "3. Sampah B3 (Bahan Berbahaya dan Beracun): Sampah yang mengandung zat berbahaya. "
                        "Contoh: baterai, pestisida, minyak bekas.",
                  );
                },
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Color(0xFF1B5E20).withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.category,
                                color: Color(0xFF1B5E20),
                                size: 35,
                              ),
                            ),
                            SizedBox(width: 15),
                            Text(
                              "Jenis-jenis Sampah 🗂️",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          "Ada 3 jenis sampah utama: organik, anorganik, dan B3.",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              "Pelajari lebih lanjut",
                              style: TextStyle(
                                color: Color(0xFF1B5E20),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward,
                              color: Color(0xFF1B5E20),
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Extra space at the bottom
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.yellow[600] ?? Colors.amber,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.info, color: Colors.white, size: 24),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Text(
                  content,
                  style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Color(0xFF1B5E20),
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        "Tutup",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
