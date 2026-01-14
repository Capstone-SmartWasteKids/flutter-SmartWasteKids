// lib/theme/app_theme.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Menyimpan semua warna konsisten yang digunakan dalam aplikasi.
class AppColors {
  const AppColors._();

  // --- Warna Utama Tema Anak-Anak ---
  static const Color primary = Color(0xFF4CAF50);      // Hijau Utama (sebelumnya primaryGreen)
  static const Color primaryVariant = Color(0xFF2E7D32); // Hijau Lebih Tua (sebelumnya secondaryGreen)
  static const Color secondary = Color(0xFFFFD600);     // Kuning Aksen Ceria

  // --- Warna Netral ---
  static const Color surface = Color(0xFFFFFEF7);       // Warna Kartu/Form (putih kekuningan)
  static const Color background = Color(0xFFE8F5E9);   // Background hijau muda
  static const Color error = Color(0xFFD32F2F);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // --- Warna Tambahan ---
  static const Color grey = Color(0xFF9E9E9E);
  static const Color greyShade = Color(0xFF757575);
}

/// Menyimpan semua gaya teks konsisten yang digunakan dalam aplikasi.
class AppTextStyles {
  const AppTextStyles._();

  // --- Gaya Teks Khusus (untuk halaman login/onsboarding) ---
  static const TextStyle funHeadline = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w900,
    color: AppColors.white,
    letterSpacing: 1.1,
  );

  static const TextStyle funSubtitle = TextStyle(
    fontSize: 16,
    color: AppColors.white,
    fontWeight: FontWeight.w500,
  );

  // --- Gaya Teks Standar (digunakan di seluruh aplikasi) ---
  static const TextStyle headline1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.primaryVariant,
  );

  static const TextStyle headline2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.primaryVariant,
  );

  static const TextStyle headline6 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.primaryVariant,
  );

  static const TextStyle bodyText1 = TextStyle(
    fontSize: 16,
    color: AppColors.black,
  );

  static const TextStyle bodyText2 = TextStyle(
    fontSize: 14,
    color: AppColors.greyShade,
  );

  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.grey,
  );
}

/// Menyediakan tema data lengkap yang dapat digunakan di MaterialApp.
/// Ini memusatkan semua pengaturan tema (warna, teks, dll) di satu tempat.
class AppTheme {
  const AppTheme._();

  /// Mengembalikan ThemeData dengan skema warna dan gaya kustom.
  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      textTheme: _textTheme,
      appBarTheme: _appBarTheme,
      elevatedButtonTheme: _elevatedButtonTheme,
      inputDecorationTheme: _inputDecorationTheme,
      // Anda bisa menambahkan tema lainnya di sini
      // cardTheme, floatingActionButtonTheme, dll.
    );
  }

  /// Skema warna berdasarkan AppColors.
  static ColorScheme get _colorScheme {
    return const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      background: AppColors.background,
      error: AppColors.error,
      onPrimary: AppColors.white,
      onSecondary: AppColors.black,
      onSurface: AppColors.black,
      onBackground: AppColors.primaryVariant,
      onError: AppColors.white,
    );
  }

  /// Tema teks berdasarkan AppTextStyles.
  static TextTheme get _textTheme {
    return const TextTheme(
      displayLarge: AppTextStyles.headline1,
      displayMedium: AppTextStyles.headline2,
      headlineLarge: AppTextStyles.headline1,
      headlineMedium: AppTextStyles.headline2,
      headlineSmall: AppTextStyles.headline6,
      bodyLarge: AppTextStyles.bodyText1,
      bodyMedium: AppTextStyles.bodyText2,
      bodySmall: AppTextStyles.caption,
      labelLarge: AppTextStyles.button,
    );
  }

  /// Tema untuk AppBar.
  static AppBarTheme get _appBarTheme {
    return AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      elevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.primary,
        statusBarIconBrightness: Brightness.light,
      ),
      titleTextStyle: AppTextStyles.headline6.copyWith(color: AppColors.white),
    );
  }

  /// Tema untuk ElevatedButton (sesuaikan dengan CustomButton Anda).
  static ElevatedButtonThemeData get _elevatedButtonTheme {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.grey,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: AppTextStyles.button,
      ),
    );
  }

  /// Tema untuk InputField (sesuaikan dengan CustomInput/CustomTextField Anda).
  static InputDecorationTheme get _inputDecorationTheme {
    return InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: AppColors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      labelStyle: AppTextStyles.bodyText2.copyWith(color: AppColors.greyShade),
      hintStyle: AppTextStyles.bodyText2.copyWith(color: AppColors.grey),
      prefixIconColor: AppColors.grey,
    );
  }
}