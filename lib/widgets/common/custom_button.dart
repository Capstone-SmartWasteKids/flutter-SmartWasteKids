// lib/widgets/common/custom_button.dart

import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? color;
  final Color? textColor;
  final double? width;
  final double? height;

  const CustomButton({
    super.key, // 1. Gunakan super.key untuk sintaksis modern
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.color,
    this.textColor,
    this.width,
    this.height = 50, // 2. Pertahankan default height
  });

  @override
  Widget build(BuildContext context) {
    // 3. Ambil tema dari context untuk memastikan konsistensi
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // 4. Mulai dengan gaya tombol dari tema, lalu gabungkan dengan kustomisasi
    ButtonStyle buttonStyle =
        theme.elevatedButtonTheme.style ?? const ButtonStyle();
    buttonStyle = buttonStyle.merge(
      ElevatedButton.styleFrom(
        // Gunakan warna kustom atau fallback ke warna primer tema
        backgroundColor: color ?? colorScheme.primary,
        // Gunakan warna teks kustom atau fallback ke warna onPrimary tema
        foregroundColor: textColor ?? colorScheme.onPrimary,
        // Atur ukuran minimum untuk memastikan tombol memiliki ukuran yang konsisten
        minimumSize: Size(width ?? double.infinity, height ?? 50),
      ),
    );

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: (isLoading || onPressed == null) ? null : onPressed,
        style: buttonStyle, // 5. Terapkan gaya yang sudah digabungkan
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  // 6. Warna indikator mengikuti warna teks tombol
                  valueColor: AlwaysStoppedAnimation<Color>(
                    textColor ?? colorScheme.onPrimary,
                  ),
                ),
              )
            : Text(text),
      ),
    );
  }
}
