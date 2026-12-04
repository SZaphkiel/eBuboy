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

final feedFilterProvider = NotifierProvider<FeedFilter, PostCategory?>(FeedFilter.new);

final feedProvider = StreamProvider<List<Post>>((ref) {
  final category = ref.watch(feedFilterProvider);
  return ref.watch(feedRepositoryProvider).watchFeed(category: category);
});

final hasUpvotedProvider = StreamProvider.family<bool, String>((ref, postId) {
  final user = ref.watch(currentUserProvider);
  return ref.watch(feedRepositoryProvider).watchHasUpvoted(postId: postId, uid: user.uid);
});
