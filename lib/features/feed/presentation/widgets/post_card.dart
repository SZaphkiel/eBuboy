import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/application/current_user_provider.dart';
import '../../application/feed_providers.dart';
import '../../domain/post.dart';
import 'badges.dart';
import 'status_chip.dart';
import 'status_update_sheet.dart';

class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final isUrgent = post.category == PostCategory.emergency &&
        post.priority != PostPriority.normal;
    final accent = AppColors.category(post.category);

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: isUrgent
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: accent, width: 2),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (post.isPinned) _PinnedBanner(color: isUrgent ? accent : AppColors.official),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 0),
            child: _Header(post: post, canModerate: user.isAdmin),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CategoryTag(category: post.category),
                const SizedBox(height: 6),
                Text(
                  post.title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(post.body, style: theme.textTheme.bodyMedium),
                if (post.status != null) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: StatusChip(
                      status: post.status!,
                      progressPercent: post.progressPercent,
                      assignedTeam: post.assignedTeam,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (post.imageUrls.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  post.imageUrls.first,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            ),
          _ActionBar(post: post),
        ],
      ),
    );
  }
}

class _PinnedBanner extends StatelessWidget {
  const _PinnedBanner({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: const Row(
        children: [
          Icon(Icons.push_pin_rounded, size: 14, color: Colors.white),
          SizedBox(width: 6),
          Text(
            'PINNED ADVISORY',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.post, required this.canModerate});

  final Post post;
  final bool canModerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = [
      _relativeTime(post.createdAt),
      if (post.locationLabel != null) post.locationLabel!,
    ].join('  ·  ');

    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: post.isOfficial
              ? AppColors.official
              : theme.colorScheme.secondaryContainer,
          foregroundImage:
              post.authorPhotoUrl != null ? NetworkImage(post.authorPhotoUrl!) : null,
          child: post.isOfficial
              ? const Icon(Icons.account_balance_rounded, size: 18, color: Colors.white)
              : Text(post.authorName.isNotEmpty ? post.authorName[0] : '?'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      post.authorName,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (post.isOfficial) ...[
                    const SizedBox(width: 6),
                    const OfficialBadge(),
                  ],
                ],
              ),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (canModerate && post.category.isTrackable)
          IconButton(
            tooltip: 'Update status',
            icon: const Icon(Icons.edit_note_rounded),
            onPressed: () => showStatusUpdateSheet(context, post),
          ),
      ],
    );
  }

  static String _relativeTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat.yMMMd().format(t);
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUpvoted = ref.watch(hasUpvotedProvider(post.id)).value ?? false;
    final color = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: () {
              final uid = ref.read(currentUserProvider).uid;
              ref.read(feedRepositoryProvider).toggleUpvote(postId: post.id, uid: uid);
            },
            icon: Icon(
              hasUpvoted ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
              color: hasUpvoted ? color.primary : color.onSurfaceVariant,
            ),
            label: Text('${post.upvoteCount}'),
          ),
          TextButton.icon(
            onPressed: () {}, // TODO: navigate to post detail / comments
            icon: Icon(Icons.mode_comment_outlined, color: color.onSurfaceVariant),
            label: Text('${post.commentCount}'),
          ),
          const Spacer(),
          if (post.status != null)
            TextButton(
              onPressed: () {}, // TODO: open transparency timeline
              child: const Text('Track'),
            ),
        ],
      ),
    );
  }
}
