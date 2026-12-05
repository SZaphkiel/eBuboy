import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/post.dart';

/// Three-step tracker (Reported → In progress → Resolved) so residents can
/// see at a glance how far along their report is.
class StatusTracker extends StatelessWidget {
  const StatusTracker({
    super.key,
    required this.status,
    this.progressPercent,
    this.assignedTeam,
  });

  final ReportStatus status;
  final int? progressPercent;
  final String? assignedTeam;

  static const _steps = ['Reported', 'In progress', 'Resolved'];

  @override
  Widget build(BuildContext context) {
    final color = AppColors.status(status);
    final current = ReportStatus.values.indexOf(status);
    final detail = [
      if (status == ReportStatus.inProgress && progressPercent != null)
        '$progressPercent% done',
      ?assignedTeam,
    ].join(' · ');

    return Semantics(
      label: 'Status: ${status.label}${detail.isEmpty ? '' : ', $detail'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (var i = 0; i < _steps.length; i++) ...[
                  _Dot(done: i <= current, active: i == current, color: color),
                  if (i < _steps.length - 1)
                    Expanded(
                      child: _Connector(
                        fill: i < current
                            ? 1
                            : (i == current &&
                                  status == ReportStatus.inProgress)
                            ? (progressPercent ?? 0).clamp(0, 100) / 100
                            : 0,
                        color: color,
                      ),
                    ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 0; i < _steps.length; i++)
                  Expanded(
                    child: Text(
                      _steps[i],
                      textAlign: switch (i) {
                        0 => TextAlign.left,
                        2 => TextAlign.right,
                        _ => TextAlign.center,
                      },
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: i == current
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: i <= current ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                  ),
              ],
            ),
            if (detail.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.engineering_rounded, size: 14, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.done, required this.active, required this.color});

  final bool done;
  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: active ? 18 : 12,
      height: active ? 18 : 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? color : Colors.white,
        border: Border.all(color: done ? color : AppColors.line, width: 2),
        boxShadow: active
            ? [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 8)]
            : null,
      ),
      child: active && done
          ? const Icon(Icons.check_rounded, size: 11, color: Colors.white)
          : null,
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({required this.fill, required this.color});

  final double fill;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: fill),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => LinearProgressIndicator(
            value: v,
            minHeight: 4,
            color: color,
            backgroundColor: AppColors.line,
          ),
        ),
      ),
    );
  }
}
