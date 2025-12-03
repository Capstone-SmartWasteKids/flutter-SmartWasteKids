// import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';

// class AppShell extends StatelessWidget {
//   final String title;
//   final Widget child;

//   const AppShell({super.key, required this.title, required this.child});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F9F9),
//       appBar: AppBar(
//         backgroundColor: Colors.greenAccent,
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Lottie.asset('assets/animations/recycle.json', height: 40),
//             const SizedBox(width: 10),
//             Text(
//               title,
//               style: const TextStyle(
//                   fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
//             ),
//           ],
//         ),
//       ),
//       body: SafeArea(child: child),
//     );
//   }
// }
