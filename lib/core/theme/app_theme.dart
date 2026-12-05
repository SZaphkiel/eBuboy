import 'package:flutter/material.dart';

import '../../features/feed/domain/post.dart';

/// Bright, friendly palette. Category and status colors live here so they
/// stay consistent across chips, cards and the tracker.
abstract final class AppColors {
  static const primary = Color(0xFF2563EB); // sky blue
  static const official = Color(0xFF2563EB);
  static const background = Color(0xFFF5F7FB);
  static const surface = Colors.white;
  static const ink = Color(0xFF101828);
  static const muted = Color(0xFF667085);
  static const line = Color(0xFFEAECF0);

  static const alertGradient = LinearGradient(
    colors: [Color(0xFFFF5A5F), Color(0xFFFF8A3D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const headerTop = Color(0xFFE0ECFF);

  static const headerGradient = LinearGradient(
    colors: [headerTop, background],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static Color category(PostCategory c) => switch (c) {
    PostCategory.emergency => const Color(0xFFF04438),
    PostCategory.meeting => const Color(0xFF7A5AF8),
    PostCategory.event => const Color(0xFF12B76A),
    PostCategory.infrastructure => const Color(0xFFF79009),
    PostCategory.concern => const Color(0xFF0BA5EC),
  };

  static Color status(ReportStatus s) => switch (s) {
    ReportStatus.pending => const Color(0xFF98A2B3),
    ReportStatus.inProgress => const Color(0xFFF79009),
    ReportStatus.resolved => const Color(0xFF12B76A),
  };

  /// Soft, low-contrast shadow used instead of card borders.
  static const softShadow = [
    BoxShadow(color: Color(0x0F101828), blurRadius: 16, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x08101828), blurRadius: 4, offset: Offset(0, 1)),
  ];
}

abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.surface,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: StadiumBorder(),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
