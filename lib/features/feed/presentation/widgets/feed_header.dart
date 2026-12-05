import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../auth/application/current_user_provider.dart';
import '../../../profile/presentation/profile_screen.dart';
import '../../application/feed_providers.dart';

/// Friendly greeting, role switch (demo), notification bell and quick stats.
class FeedHeader extends ConsumerWidget {
  const FeedHeader({super.key});

  static String _greeting(DateTime now) {
    final h = now.hour;
    if (h < 12) return 'Magandang umaga';
    if (h < 18) return 'Magandang hapon';
    return 'Magandang gabi';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final stats = ref.watch(feedStatsProvider).value;
    final text = Theme.of(context).textTheme;
    final firstName = user.displayName.split(' ').first;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_greeting(DateTime.now())}, $firstName 👋',
                      style: text.titleMedium?.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "What's happening in the barangay",
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              _BellButton(onTap: () {}),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Open profile',
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileScreen(),
                    ),
                  ),
                  child: Hero(
                    tag: 'profile-avatar',
                    child: UserAvatar(user: user, size: 44, ring: true),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _StatPill(
                icon: Icons.campaign_rounded,
                color: const Color(0xFFF04438),
                value: stats?.alerts,
                label: 'Alerts',
              ),
              const SizedBox(width: 8),
              _StatPill(
                icon: Icons.construction_rounded,
                color: const Color(0xFFF79009),
                value: stats?.ongoing,
                label: 'Ongoing',
              ),
              const SizedBox(width: 8),
              _StatPill(
                icon: Icons.check_circle_rounded,
                color: const Color(0xFF12B76A),
                value: stats?.resolved,
                label: 'Fixed',
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final int? value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      value?.toString() ?? '–',
                      key: ValueKey(value),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Badge(
            smallSize: 9,
            backgroundColor: Color(0xFFF04438),
            child: Icon(
              Icons.notifications_none_rounded,
              semanticLabel: 'Notifications',
            ),
          ),
        ),
      ),
    );
  }
}
