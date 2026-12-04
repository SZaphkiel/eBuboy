import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/current_user_provider.dart';
import '../application/feed_providers.dart';
import 'widgets/category_filter_bar.dart';
import 'widgets/post_card.dart';

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('eBarangay'),
        actions: [
          // Demo-only: preview the admin experience without real auth.
          if (!kUseFirebase)
            TextButton.icon(
              onPressed: () => ref.read(currentUserProvider.notifier).toggleRole(),
              icon: Icon(user.isAdmin ? Icons.admin_panel_settings : Icons.person),
              label: Text(user.isAdmin ? 'Admin' : 'Resident'),
            ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(52),
          child: CategoryFilterBar(),
        ),
      ),
      body: RefreshIndicator(
        // Firestore streams are live; pull-to-refresh just re-subscribes.
        onRefresh: () async => ref.invalidate(feedProvider),
        child: feed.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _Message(
            icon: Icons.cloud_off_rounded,
            text: 'Could not load the feed.\n$e',
          ),
          data: (posts) => posts.isEmpty
              ? const _Message(icon: Icons.inbox_outlined, text: 'No posts in this category yet.')
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 6, bottom: 96),
                  itemCount: posts.length,
                  itemBuilder: (_, i) => PostCard(key: ValueKey(posts[i].id), post: posts[i]),
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {}, // TODO: push CreatePostScreen
        icon: Icon(user.isAdmin ? Icons.campaign_rounded : Icons.add_rounded),
        label: Text(user.isAdmin ? 'Announce' : 'Report'),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    // Scrollable so RefreshIndicator still works on empty/error states.
    return ListView(
      children: [
        const SizedBox(height: 120),
        Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center),
      ],
    );
  }
}
