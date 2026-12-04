import 'package:flutter/material.dart';

import '../../features/feed/domain/post.dart';

/// Central palette so category and status colors stay consistent everywhere.
abstract final class AppColors {
  static const seed = Color(0xFF0B5FA5); // civic blue
  static const official = Color(0xFF0B5FA5);

  static Color category(PostCategory c) => switch (c) {
        PostCategory.emergency => const Color(0xFFD32F2F),
        PostCategory.meeting => const Color(0xFF5E35B1),
        PostCategory.event => const Color(0xFF2E7D32),
        PostCategory.infrastructure => const Color(0xFFEF6C00),
        PostCategory.concern => const Color(0xFF546E7A),
      };

  static Color status(ReportStatus s) => switch (s) {
        ReportStatus.pending => const Color(0xFF9E9E9E),
        ReportStatus.inProgress => const Color(0xFFF9A825),
        ReportStatus.resolved => const Color(0xFF2E7D32),
      };
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.seed, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surfaceContainerLowest,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: const ChipThemeData(showCheckmark: false),
    );
  }
}
