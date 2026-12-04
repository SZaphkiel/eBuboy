import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/post.dart';

/// Status pill for trackable reports, with an optional progress bar for
/// ongoing repairs so residents can see work moving.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.progressPercent, this.assignedTeam});

  final ReportStatus status;
  final int? progressPercent;
  final String? assignedTeam;

  IconData get _icon => switch (status) {
        ReportStatus.pending => Icons.schedule_rounded,
        ReportStatus.inProgress => Icons.engineering_rounded,
        ReportStatus.resolved => Icons.check_circle_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final color = AppColors.status(status);
    final theme = Theme.of(context);
    final showProgress = status == ReportStatus.inProgress && progressPercent != null;

    return Semantics(
      label: 'Status: ${status.label}'
          '${showProgress ? ', $progressPercent percent complete' : ''}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_icon, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  status.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (assignedTeam != null) ...[
                  Text('  ·  ', style: theme.textTheme.labelSmall),
                  Flexible(
                    child: Text(
                      assignedTeam!,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ],
              ],
            ),
            if (showProgress) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progressPercent!.clamp(0, 100) / 100,
                  minHeight: 6,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.2),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
