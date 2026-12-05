import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/status_bar_scrim.dart';
import '../../auth/application/current_user_provider.dart';
import '../application/feed_providers.dart';
import '../domain/post.dart';
import 'widgets/alert_hero_card.dart';
import 'widgets/category_filter_bar.dart';
import 'widgets/fade_in_slide.dart';
import 'widgets/feed_header.dart';
import 'widgets/post_card.dart';

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider);
    final alerts = ref.watch(activeAlertsProvider).value ?? const <Post>[];
    final alertIds = {for (final a in alerts) a.id};
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      body: StatusBarScrim(
        child: RefreshIndicator(
          // Firestore streams are live; pull-to-refresh just re-subscribes.
          onRefresh: () async {
            ref.invalidate(feedProvider);
            ref.invalidate(activeAlertsProvider);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              const SliverToBoxAdapter(child: FeedHeader()),
              const SliverPersistentHeader(
                pinned: true,
                delegate: _ChipsHeader(),
              ),
              // Live emergencies always stay on top, whatever filter is chosen.
              SliverList.builder(
                itemCount: alerts.length,
                itemBuilder: (_, i) => FadeInSlide(
                  key: ValueKey('alert-${alerts[i].id}'),
                  child: AlertHeroCard(post: alerts[i]),
                ),
              ),
              const SliverToBoxAdapter(
                child: _SectionTitle('Latest from the community'),
              ),
              ...feed.when(
                skipLoadingOnReload: true,
                loading: () => [
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (e, _) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Message(
                      emoji: '📡',
                      title: "Can't reach the barangay feed",
                      subtitle:
                          'Check your connection and pull down to retry.\n$e',
                    ),
                  ),
                ],
                data: (all) {
                  final posts = all
                      .where((p) => !alertIds.contains(p.id))
                      .toList();
                  if (posts.isEmpty) {
                    return [
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: _Message(
                          emoji: '🌤️',
                          title: 'All quiet here',
                          subtitle:
                              'Nothing in this category yet. Be the first to post!',
                        ),
                      ),
                    ];
                  }
                  return [
                    SliverPadding(
                      padding: const EdgeInsets.only(bottom: 100),
                      sliver: SliverList.builder(
                        itemCount: posts.length,
                        itemBuilder: (_, i) => FadeInSlide(
                          key: ValueKey(posts[i].id),
                          delay: Duration(milliseconds: 50 * i.clamp(0, 6)),
                          child: PostCard(post: posts[i]),
                        ),
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {}, // TODO: push CreatePostScreen
        icon: Icon(user.isAdmin ? Icons.campaign_rounded : Icons.add_rounded),
        label: Text(
          user.isAdmin ? 'Announce' : 'Report',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _ChipsHeader extends SliverPersistentHeaderDelegate {
  const _ChipsHeader();

  @override
  double get minExtent => CategoryFilterBar.height;
  @override
  double get maxExtent => CategoryFilterBar.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: overlapsContent || shrinkOffset > 0
            ? const [
                BoxShadow(
                  color: Color(0x14101828),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: const CategoryFilterBar(),
    );
  }

  @override
  bool shouldRebuild(covariant _ChipsHeader oldDelegate) => false;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  final String emoji;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 120),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
