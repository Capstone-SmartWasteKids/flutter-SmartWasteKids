// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';
// import 'deskription.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:tflite_flutter/tflite_flutter.dart';
// import '../achivement/achievement_controller.dart';

// class CameraPage extends StatefulWidget {
//   const CameraPage({super.key});

//   @override
//   State<CameraPage> createState() => _CameraPageState();
// }

// class _CameraPageState extends State<CameraPage> {
//   File? _image;
//   String _result = "";

//   final picker = ImagePicker();

//   Future pickImage() async {
//     final pickedFile = await picker.pickImage(source: ImageSource.camera);
//     if (pickedFile == null) return;

//     final directory = await getApplicationDocumentsDirectory();
//     final imageFile = File(
//       '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.png',
//     );
//     await File(pickedFile.path).copy(imageFile.path);

//     setState(() {
//       _image = imageFile;
//     });

//     // jalankan deteksi sampah
//     await runModel(imageFile.path);

//     // Tambah point deteksi
//     AchievementController.instance.addDetectPoints();

//     // Lanjut ke halaman deskripsi
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) =>
//             DescriptionPage(imagePath: imageFile.path, result: _result),
//       ),
//     );
//   }

//   Future runModel(String imagePath) async {
//     try {
//       final interpreter = await Interpreter.fromAsset(
//         'assets/models/model_sampah_mobilenet_final.tflite',
//       );
//       // placeholder input tensor
//       // sesuaikan input/output model
//       // contoh: hasil prediksi disimpan di _result
//       _result = "Sampah Plastik";
//       interpreter.close();
//     } catch (e) {
//       _result = "Error deteksi";
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Scan Sampah")),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             _image != null
//                 ? Image.file(_image!, height: 200)
//                 : const Icon(Icons.camera_alt, size: 100),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: pickImage,
//               child: const Text("Ambil Foto Sampah"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
