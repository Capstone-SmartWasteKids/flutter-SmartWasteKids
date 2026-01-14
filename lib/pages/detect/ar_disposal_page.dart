// lib/pages/detect/ar_disposal_page.dart

import 'package:flutter/material.dart';
import 'package:smartwaste/models/models.dart';
import 'package:smartwaste/theme/app_theme.dart';
import 'package:smartwaste/widgets/common/custom_button.dart';

// CATATAN: Ini adalah SIMULASI AR.
// Implementasi AR sebenarnya memerlukan paket seperti 'ar_flutter_plugin'
// dan pengaturan proyek yang kompleks (ARCore untuk Android, ARKit untuk iOS).
class ArDisposalPage extends StatefulWidget {
  final WasteItem? wasteItem;

  const ArDisposalPage({Key? key, this.wasteItem}) : super(key: key);

  @override
  _ArDisposalPageState createState() => _ArDisposalPageState();
}

class _ArDisposalPageState extends State<ArDisposalPage>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mode AR Buang Sampah'),
        backgroundColor: AppColors.primary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Area "Kamera" Simulasi
            Container(
              height: 400,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (widget.wasteItem != null)
                    AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: 1.0 + (_animation.value * 0.2),
                          child: Icon(
                            Icons.delete_outline,
                            color: AppColors.primary,
                            size: 100,
                          ),
                        );
                      },
                    ),
                  const Text(
                    'Area AR (Simulasi)',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Arahkan ke tempat sampah ${widget.wasteItem?.category.name ?? '...'}',
              style: AppTextStyles.bodyText1,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Tandai Sebagai Terbuang',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sampah berhasil ditandai!'),
                    backgroundColor: AppColors.primary,
                  ),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}