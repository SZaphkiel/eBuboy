import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/current_user_provider.dart';
import '../data/demo_feed_repository.dart';
import '../data/feed_repository.dart';
import '../domain/post.dart';

const kUseFirebase = bool.fromEnvironment('USE_FIREBASE');

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => kUseFirebase
      ? FirestoreFeedRepository(FirebaseFirestore.instance)
      : DemoFeedRepository(),
);

/// Selected category chip. `null` means "All".
class FeedFilter extends Notifier<PostCategory?> {
  @override
  PostCategory? build() => null;

  void select(PostCategory? category) => state = category;
}

final feedFilterProvider = NotifierProvider<FeedFilter, PostCategory?>(
  FeedFilter.new,
);

final feedProvider = StreamProvider<List<Post>>((ref) {
  final category = ref.watch(feedFilterProvider);
  return ref.watch(feedRepositoryProvider).watchFeed(category: category);
});

/// Pinned critical/high emergencies, shown as the alert hero above the feed.
final activeAlertsProvider = StreamProvider<List<Post>>((ref) {
  return ref
      .watch(feedRepositoryProvider)
      .watchFeed(category: PostCategory.emergency, limit: 10)
      .map(
        (posts) => posts
            .where((p) => p.isPinned && p.priority != PostPriority.normal)
            .toList(),
      );
});

class FeedStats {
  const FeedStats({
    required this.alerts,
    required this.ongoing,
    required this.resolved,
  });
  final int alerts;
  final int ongoing;
  final int resolved;
}

/// Small at-a-glance numbers for the header. For production, swap this for
/// Firestore aggregation `count()` queries or a stats doc kept by a function.
final feedStatsProvider = StreamProvider<FeedStats>((ref) {
  return ref
      .watch(feedRepositoryProvider)
      .watchFeed(limit: 200)
      .map(
        (posts) => FeedStats(
          alerts: posts
              .where((p) => p.category == PostCategory.emergency)
              .length,
          ongoing: posts
              .where((p) => p.status == ReportStatus.inProgress)
              .length,
          resolved: posts
              .where((p) => p.status == ReportStatus.resolved)
              .length,
        ),
      );
});

final hasUpvotedProvider = StreamProvider.family<bool, String>((ref, postId) {
  final user = ref.watch(currentUserProvider);
  return ref
      .watch(feedRepositoryProvider)
      .watchHasUpvoted(postId: postId, uid: user.uid);
});
