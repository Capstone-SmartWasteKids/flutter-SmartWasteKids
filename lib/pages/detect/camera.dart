import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'deskription.dart';

class CameraPage extends StatelessWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text("Deteksi Sampah"),
      //   backgroundColor: Colors.green,
      // ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animasi Lottie Scan Matrix
            Lottie.asset(
              'assets/animations/Scan Matrix.json',
              height: 200,
              repeat: true,
            ),
            const SizedBox(height: 20),
            const Text(
              "Simulasi kamera deteksi sampah",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DeskriptionPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 15,
                ),
              ),
              child: const Text("Scan Sampah", style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
