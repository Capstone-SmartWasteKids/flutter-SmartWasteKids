// lib/widgets/layouts/screen_layout.dart

import 'package:flutter/material.dart';
import 'package:smartwaste/theme/app_theme.dart';
import 'package:smartwaste/widgets/common/loading_indicator.dart';

class ScreenLayout extends StatelessWidget {
  final Widget child;
  final String? appBarTitle;
  final List<Widget>? actions;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  const ScreenLayout({
    Key? key,
    required this.child,
    this.appBarTitle,
    this.actions,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBarTitle != null
          ? AppBar(
              title: Text(appBarTitle!),
              backgroundColor: AppColors.primary,
              actions: actions,
              elevation: 0,
            )
          : null,
      body: Stack(
        children: [
          // Main content
          RefreshIndicator(
            onRefresh: () async {
              if (onRetry != null) onRetry!();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: child,
            ),
          ),
          // Loading overlay
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const LoadingIndicator(message: 'Memuat...'),
            ),
          // Error message overlay
          if (errorMessage != null && !isLoading)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      errorMessage!,
                      style: AppTextStyles.bodyText1,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    if (onRetry != null)
                      ElevatedButton(
                        onPressed: onRetry,
                        child: const Text('Coba Lagi'),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}