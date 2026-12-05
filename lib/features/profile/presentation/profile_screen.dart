import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/status_bar_scrim.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../auth/application/current_user_provider.dart';
import '../../auth/domain/app_user.dart';
import '../../feed/application/feed_providers.dart';
import '../../feed/domain/post.dart';
import '../../feed/presentation/widgets/time_ago.dart';
import '../../notifications/application/notification_prefs_provider.dart';
import '../application/profile_providers.dart';
import 'widgets/edit_profile_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final posts = ref.watch(myPostsProvider);

    return Scaffold(
      body: StatusBarScrim(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _Header(user: user)),
            const SliverToBoxAdapter(child: _StatsCard()),
            if (user.isAdmin) ...[
              const SliverToBoxAdapter(child: _SectionTitle('Official tools')),
              const SliverToBoxAdapter(child: _AdminTools()),
            ],
            SliverToBoxAdapter(
              child: _SectionTitle(
                user.isAdmin ? 'My announcements' : 'My reports',
                trailing: posts.value?.isNotEmpty == true
                    ? '${posts.value!.length}'
                    : null,
              ),
            ),
            ...posts.when(
              loading: () => [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              ],
              error: (e, _) => [
                SliverToBoxAdapter(child: _EmptyReports(error: '$e')),
              ],
              data: (list) => list.isEmpty
                  ? [
                      SliverToBoxAdapter(
                        child: _EmptyReports(isAdmin: user.isAdmin),
                      ),
                    ]
                  : [
                      SliverList.builder(
                        itemCount: list.length,
                        itemBuilder: (_, i) => _ReportTile(post: list[i]),
                      ),
                    ],
            ),
            const SliverToBoxAdapter(child: _SectionTitle('Notifications')),
            const SliverToBoxAdapter(child: _NotificationSettings()),
            const SliverToBoxAdapter(child: _SectionTitle('Account')),
            const SliverToBoxAdapter(child: _AccountSettings()),
            if (!kUseFirebase) ...[
              const SliverToBoxAdapter(child: _SectionTitle('Demo')),
              const SliverToBoxAdapter(child: _DemoSettings()),
            ],
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 40),
                child: Text(
                  'eBarangay · version 0.1.0',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final location = [
      ?user.purok,
      if (user.street?.isNotEmpty == true) user.street!,
    ].join(' · ');

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 20),
      child: Column(
        children: [
          Row(
            children: [
              if (Navigator.of(context).canPop())
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                )
              else
                const SizedBox(width: 48),
              const Expanded(
                child: Text(
                  'Profile',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Edit profile',
                onPressed: () => showEditProfileSheet(context),
                icon: const Icon(Icons.edit_outlined, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Hero(
            tag: 'profile-avatar',
            child: UserAvatar(user: user, size: 96, ring: true),
          ),
          const SizedBox(height: 14),
          Text(
            user.displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _RolePill(user: user),
              if (location.isNotEmpty)
                _InfoPill(icon: Icons.place_outlined, label: location),
            ],
          ),
        ],
      ),
    );
  }
}

class _RolePill extends StatelessWidget {
  const _RolePill({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final color = user.isAdmin ? AppColors.official : const Color(0xFF12B76A);
    final label = user.isAdmin
        ? (user.position ?? 'Barangay Official')
        : 'Verified Resident';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            user.isAdmin ? Icons.verified_rounded : Icons.home_rounded,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.muted),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ─── Stats ───────────────────────────────────────────────────────────────

class _StatsCard extends ConsumerWidget {
  const _StatsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(profileStatsProvider);
    final isAdmin = ref.watch(currentUserProvider.select((u) => u.isAdmin));

    Widget cell(String value, String label, Color color) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );

    Widget divider() => Container(width: 1, height: 32, color: AppColors.line);

    return _Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          cell(
            '${stats?.reports ?? '–'}',
            isAdmin ? 'Posts' : 'Reports',
            AppColors.primary,
          ),
          divider(),
          cell('${stats?.upvotes ?? '–'}', 'Upvotes', const Color(0xFF7A5AF8)),
          divider(),
          cell(
            '${stats?.resolved ?? '–'}',
            'Resolved',
            const Color(0xFF12B76A),
          ),
        ],
      ),
    );
  }
}

// ─── My reports ──────────────────────────────────────────────────────────

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.category(post.category);
    final status = post.status;

    return _Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {}, // TODO: open post detail / transparency timeline
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(post.category.icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (status != null) ...[
                          _StatusDot(status: status),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          timeAgo(post.createdAt),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    if (status == ReportStatus.inProgress &&
                        post.progressPercent != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: post.progressPercent! / 100,
                          minHeight: 5,
                          color: AppColors.status(ReportStatus.inProgress),
                          backgroundColor: AppColors.line,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.status(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyReports extends StatelessWidget {
  const _EmptyReports({this.isAdmin = false, this.error});

  final bool isAdmin;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return _Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            error != null ? '📡' : '📝',
            style: const TextStyle(fontSize: 36),
          ),
          const SizedBox(height: 8),
          Text(
            error != null
                ? "Couldn't load your posts"
                : isAdmin
                ? 'No announcements yet'
                : "You haven't reported anything yet",
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            error ??
                (isAdmin
                    ? 'Announcements you publish will appear here.'
                    : 'Spotted a broken streetlight or a clogged canal? Let the barangay know.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ─── Notifications ───────────────────────────────────────────────────────

class _NotificationSettings extends ConsumerWidget {
  const _NotificationSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPrefsProvider);
    final notifier = ref.read(notificationPrefsProvider.notifier);

    return _Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(
        children: [
          _SettingRow(
            icon: PostCategory.emergency.icon,
            color: AppColors.category(PostCategory.emergency),
            title: 'Emergencies & accidents',
            subtitle: 'Always on, so you never miss a warning',
            trailing: const Icon(
              Icons.lock_rounded,
              size: 18,
              color: AppColors.muted,
            ),
          ),
          for (final c in NotificationPrefs.optional) ...[
            const _RowDivider(),
            _SettingRow(
              icon: c.icon,
              color: AppColors.category(c),
              title: c.label,
              trailing: Switch.adaptive(
                value: prefs[c] ?? false,
                onChanged: (v) => notifier.set(c, v),
              ),
              onTap: () => notifier.set(c, !(prefs[c] ?? false)),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Account ─────────────────────────────────────────────────────────────

class _AccountSettings extends ConsumerWidget {
  const _AccountSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);

    return _Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(
        children: [
          _SettingRow(
            icon: Icons.person_outline_rounded,
            color: AppColors.primary,
            title: 'Edit profile',
            subtitle: 'Name, purok and street',
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
            ),
            onTap: () => showEditProfileSheet(context),
          ),
          const _RowDivider(),
          _SettingRow(
            icon: Icons.translate_rounded,
            color: const Color(0xFF7A5AF8),
            title: 'Language',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  language.label,
                  style: const TextStyle(color: AppColors.muted),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
            onTap: () => _pickLanguage(context, ref, language),
          ),
          const _RowDivider(),
          _SettingRow(
            icon: Icons.help_outline_rounded,
            color: const Color(0xFF0BA5EC),
            title: 'Help & about',
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
            ),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'eBarangay',
              applicationVersion: '0.1.0',
              children: const [
                Text(
                  'Stay informed about emergencies, meetings, events and repairs '
                  'in your barangay.',
                ),
              ],
            ),
          ),
          const _RowDivider(),
          _SettingRow(
            icon: Icons.logout_rounded,
            color: const Color(0xFFF04438),
            title: 'Sign out',
            titleColor: const Color(0xFFF04438),
            onTap: () => _confirmSignOut(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    AppLanguage current,
  ) async {
    final picked = await showDialog<AppLanguage>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Language'),
        children: [
          for (final l in AppLanguage.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, l),
              child: Row(
                children: [
                  Expanded(child: Text(l.label)),
                  if (l == current)
                    const Icon(Icons.check_rounded, color: AppColors.primary),
                ],
              ),
            ),
        ],
      ),
    );
    if (picked != null) ref.read(languageProvider.notifier).set(picked);
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          "You'll stop receiving alerts on this phone until you sign in again.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF04438),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    ref.read(currentUserProvider.notifier).signOut();
    // TODO: route to the sign-in screen once Firebase Auth is wired.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed out (demo): session reset')),
    );
  }
}

// ─── Admin & demo ────────────────────────────────────────────────────────

class _AdminTools extends StatelessWidget {
  const _AdminTools();

  void _soon(BuildContext context, String what) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$what is coming soon')));

  @override
  Widget build(BuildContext context) {
    return _Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(
        children: [
          _SettingRow(
            icon: Icons.shield_outlined,
            color: const Color(0xFFF79009),
            title: 'Moderation queue',
            subtitle: 'Review flagged posts',
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
            ),
            onTap: () => _soon(context, 'Moderation queue'),
          ),
          const _RowDivider(),
          _SettingRow(
            icon: Icons.insights_rounded,
            color: AppColors.primary,
            title: 'Open issues dashboard',
            subtitle: 'Reports by purok and status',
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
            ),
            onTap: () => _soon(context, 'The dashboard'),
          ),
        ],
      ),
    );
  }
}

class _DemoSettings extends ConsumerWidget {
  const _DemoSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(currentUserProvider.select((u) => u.isAdmin));
    return _Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: _SettingRow(
        icon: Icons.swap_horiz_rounded,
        color: AppColors.muted,
        title: 'View as barangay official',
        subtitle: 'Preview the admin experience',
        trailing: Switch.adaptive(
          value: isAdmin,
          onChanged: (_) => ref.read(currentUserProvider.notifier).toggleRole(),
        ),
        onTap: () => ref.read(currentUserProvider.notifier).toggleRole(),
      ),
    );
  }
}

// ─── Building blocks ─────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child, this.margin, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.softShadow,
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                trailing!,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: titleColor ?? AppColors.ink,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, indent: 62, color: AppColors.line);
}
