import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/post.dart';

/// "Official" badge shown next to barangay-official authors.
class OfficialBadge extends StatelessWidget {
  const OfficialBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Posted by a verified barangay official',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.official.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_rounded, size: 13, color: AppColors.official),
            SizedBox(width: 3),
            Text(
              'Official',
              style: TextStyle(
                color: AppColors.official,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tinted pill with the category's icon and short label.
class CategoryTag extends StatelessWidget {
  const CategoryTag({super.key, required this.category});

  final PostCategory category;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.category(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            category.shortLabel,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
