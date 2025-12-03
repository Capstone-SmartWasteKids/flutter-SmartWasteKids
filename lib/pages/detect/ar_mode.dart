import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ARModePage extends StatelessWidget {
  const ARModePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AR Mode - Deteksi Sampah"),
        backgroundColor: Colors.green,
      ),
      body: Stack(
        children: [
          // Placeholder kamera/AR background
          Container(
            color: Colors.black12,
            child: Center(
              child: Lottie.asset(
                'assets/animations/Scan Matrix.json', // animasi deteksi AR
                width: 250,
                height: 250,
                repeat: true,
              ),
            ),
          ),

          // Overlay info point
          Positioned(
            top: 30,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.yellow.shade700,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: const [
                  Icon(Icons.star, color: Colors.white),
                  SizedBox(width: 5),
                  Text(
                    "Points: 0",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Tombol Selesai Jelajah
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Selesai Jelajah",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
