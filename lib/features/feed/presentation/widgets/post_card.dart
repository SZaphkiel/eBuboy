import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/application/current_user_provider.dart';
import '../../application/feed_providers.dart';
import '../../domain/post.dart';
import 'badges.dart';
import 'status_chip.dart';
import 'status_update_sheet.dart';
import 'time_ago.dart';
import 'upvote_button.dart';

class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final user = ref.watch(currentUserProvider);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.softShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(post: post, canModerate: user.isAdmin),
            const SizedBox(height: 12),
            Row(
              children: [
                CategoryTag(category: post.category),
                if (post.isPinned) ...[
                  const SizedBox(width: 6),
                  const _PinnedTag(),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              post.title,
              style: text.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              post.body,
              style: text.bodyMedium?.copyWith(
                color: const Color(0xFF475467),
                height: 1.4,
              ),
            ),
            if (post.imageUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    post.imageUrls.first,
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) => progress == null
                        ? child
                        : const ColoredBox(color: AppColors.background),
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: AppColors.background,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (post.status != null) ...[
              const SizedBox(height: 12),
              StatusTracker(
                status: post.status!,
                progressPercent: post.progressPercent,
                assignedTeam: post.assignedTeam,
              ),
            ],
            const SizedBox(height: 4),
            _ActionBar(post: post),
          ],
        ),
      ),
    );
  }
}

class _PinnedTag extends StatelessWidget {
  const _PinnedTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF0C7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.push_pin_rounded, size: 12, color: Color(0xFFB54708)),
          SizedBox(width: 3),
          Text(
            'Pinned',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFFB54708),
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
    final accent = AppColors.category(post.category);

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: post.isOfficial
                ? const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
                  )
                : LinearGradient(
                    colors: [
                      accent.withValues(alpha: 0.85),
                      accent.withValues(alpha: 0.5),
                    ],
                  ),
            image: post.authorPhotoUrl != null
                ? DecorationImage(
                    image: NetworkImage(post.authorPhotoUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          alignment: Alignment.center,
          child: post.authorPhotoUrl != null
              ? null
              : post.isOfficial
              ? const Icon(
                  Icons.account_balance_rounded,
                  size: 19,
                  color: Colors.white,
                )
              : Text(
                  post.authorName.isNotEmpty
                      ? post.authorName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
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
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (post.isOfficial) ...[
                    const SizedBox(width: 6),
                    const OfficialBadge(),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    timeAgo(post.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  if (post.locationLabel != null) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        '·',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ),
                    const Icon(
                      Icons.place_outlined,
                      size: 13,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        post.locationLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (canModerate && post.category.isTrackable)
          IconButton(
            tooltip: 'Update status',
            style: IconButton.styleFrom(backgroundColor: AppColors.background),
            icon: const Icon(Icons.edit_note_rounded, color: AppColors.primary),
            onPressed: () => showStatusUpdateSheet(context, post),
          ),
      ],
    );
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUpvoted = ref.watch(hasUpvotedProvider(post.id)).value ?? false;

    return Row(
      children: [
        UpvoteButton(
          count: post.upvoteCount,
          active: hasUpvoted,
          onTap: () {
            final uid = ref.read(currentUserProvider).uid;
            ref
                .read(feedRepositoryProvider)
                .toggleUpvote(postId: post.id, uid: uid);
          },
        ),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.muted,
            shape: const StadiumBorder(),
          ),
          onPressed: () {}, // TODO: navigate to post detail / comments
          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
          label: Text(
            '${post.commentCount}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const Spacer(),
        if (post.status != null)
          FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              foregroundColor: AppColors.primary,
            ),
            onPressed: () {}, // TODO: open transparency timeline
            icon: const Icon(Icons.timeline_rounded, size: 16),
            label: const Text('Track'),
          )
        else
          IconButton(
            tooltip: 'Share',
            onPressed: () {}, // TODO: share sheet
            icon: const Icon(
              Icons.ios_share_rounded,
              size: 20,
              color: AppColors.muted,
            ),
          ),
      ],
    );
  }
}
