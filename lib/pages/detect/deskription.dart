import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'ar_mode.dart'; // pastikan ada file ar_mode.dart

class DeskriptionPage extends StatelessWidget {
  const DeskriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy data
    final sampahName = "Botol Plastik";
    final jenis = "Anorganik";
    final daurUlang =
        "Ya, bisa dijadikan vas bunga, tempat pensil, atau kerajinan lainnya.";
    final lamaTerurai = "450 Tahun";

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Deskripsi Sampah",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        backgroundColor: Colors.green.shade400,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.blue.shade50],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Animasi Lottie
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Lottie.asset(
                    'assets/animations/ecology.json', // pastikan ada file json
                    fit: BoxFit.contain,
                    repeat: true,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Kartu informasi sampah
              _buildInfoCard(
                "Nama Sampah",
                sampahName,
                Icons.recycling,
                Colors.yellow.shade100,
                Colors.green.shade800,
              ),
              const SizedBox(height: 15),
              _buildInfoCard(
                "Jenis Sampah",
                jenis,
                Icons.category,
                Colors.purple.shade100,
                Colors.deepPurple.shade800,
              ),
              const SizedBox(height: 15),
              _buildInfoCard(
                "Dapat Didaur Ulang",
                daurUlang,
                Icons.autorenew,
                Colors.blue.shade100,
                Colors.blue.shade800,
              ),
              const SizedBox(height: 15),
              _buildInfoCard(
                "Lama Terurai",
                lamaTerurai,
                Icons.hourglass_bottom,
                Colors.red.shade100,
                Colors.red.shade800,
              ),
              const SizedBox(height: 30),

              // Tips
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.orange.shade300, width: 2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lightbulb,
                        color: Colors.orange,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        "Kumpulkan point dengan mendeteksi sampah dan belajar cara membuang sampah yang benar!",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Tombol mulai jelajah
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.play_arrow, size: 28),
                  label: const Text(
                    "Mulai Jelajah TongSampah",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ARModePage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: bgColor.withOpacity(0.8), width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: textColor, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
