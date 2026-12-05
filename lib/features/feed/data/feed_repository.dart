import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/post.dart';

abstract interface class FeedRepository {
  /// Pinned official posts first, then newest. `category == null` → all.
  Stream<List<Post>> watchFeed({PostCategory? category, int limit = 30});

  /// Posts written by one user, newest first (for the profile page).
  Stream<List<Post>> watchUserPosts(String uid, {int limit = 50});

  Stream<bool> watchHasUpvoted({required String postId, required String uid});

  Future<void> toggleUpvote({required String postId, required String uid});

  /// Admin only (enforced by security rules): appends a transparency log
  /// entry and updates the post's denormalized status in one batch.
  Future<void> updateStatus({
    required String postId,
    required ReportStatus status,
    required String adminUid,
    required String adminName,
    required String note,
    String? assignedTeam,
    int? progressPercent,
    List<String> photoUrls = const [],
  });
}

class FirestoreFeedRepository implements FeedRepository {
  FirestoreFeedRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _db.collection('posts');

  @override
  Stream<List<Post>> watchFeed({PostCategory? category, int limit = 30}) {
    // Requires the composite indexes in firestore.indexes.json.
    Query<Map<String, dynamic>> q = _posts.where(
      'moderation',
      isEqualTo: 'visible',
    );
    if (category != null) q = q.where('category', isEqualTo: category.id);
    q = q
        .orderBy('isPinned', descending: true)
        .orderBy('createdAt', descending: true)
        .limit(limit);
    return q.snapshots().map((s) => s.docs.map(Post.fromFirestore).toList());
  }

  @override
  Stream<List<Post>> watchUserPosts(String uid, {int limit = 50}) => _posts
      // `moderation` filter keeps the query within what the rules allow.
      .where('authorId', isEqualTo: uid)
      .where('moderation', isEqualTo: 'visible')
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map(Post.fromFirestore).toList());

  @override
  Stream<bool> watchHasUpvoted({required String postId, required String uid}) =>
      _posts
          .doc(postId)
          .collection('upvotes')
          .doc(uid)
          .snapshots()
          .map((d) => d.exists);

  @override
  Future<void> toggleUpvote({
    required String postId,
    required String uid,
  }) async {
    // The upvote doc is the source of truth; a Cloud Function trigger keeps
    // posts/{id}.upvoteCount in sync so clients can't tamper with the count.
    final ref = _posts.doc(postId).collection('upvotes').doc(uid);
    final snap = await ref.get();
    if (snap.exists) {
      await ref.delete();
    } else {
      await ref.set({'createdAt': FieldValue.serverTimestamp()});
    }
  }

  @override
  Future<void> updateStatus({
    required String postId,
    required ReportStatus status,
    required String adminUid,
    required String adminName,
    required String note,
    String? assignedTeam,
    int? progressPercent,
    List<String> photoUrls = const [],
  }) {
    final postRef = _posts.doc(postId);
    final logRef = postRef.collection('statusUpdates').doc();
    final batch = _db.batch()
      ..set(logRef, {
        'status': status.id,
        'note': note,
        'assignedTeam': assignedTeam,
        'progressPercent': progressPercent,
        'photoUrls': photoUrls,
        'updatedBy': adminUid,
        'updatedByName': adminName,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..update(postRef, {
        'status': status.id,
        'assignedTeam': ?assignedTeam,
        'progressPercent': ?progressPercent,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    return batch.commit();
  }
}
