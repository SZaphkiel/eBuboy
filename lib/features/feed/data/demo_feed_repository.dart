import 'dart:async';

import '../../auth/domain/app_user.dart';
import '../domain/post.dart';
import 'feed_repository.dart';

/// In-memory repository so the UI runs before Firebase is configured.
/// Enable Firestore with `--dart-define=USE_FIREBASE=true`.
class DemoFeedRepository implements FeedRepository {
  DemoFeedRepository() : _posts = _seed();

  final List<Post> _posts;
  final Set<String> _upvotes = {}; // "$postId|$uid"
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Post>> watchFeed({
    PostCategory? category,
    int limit = 30,
  }) async* {
    List<Post> snapshot() {
      final list =
          _posts
              .where((p) => category == null || p.category == category)
              .toList()
            ..sort((a, b) {
              if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
              return b.createdAt.compareTo(a.createdAt);
            });
      return list.take(limit).toList();
    }

    yield snapshot();
    await for (final _ in _changes.stream) {
      yield snapshot();
    }
  }

  @override
  Stream<List<Post>> watchUserPosts(String uid, {int limit = 50}) async* {
    List<Post> snapshot() =>
        (_posts.where((p) => p.authorId == uid).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
            .take(limit)
            .toList();

    yield snapshot();
    await for (final _ in _changes.stream) {
      yield snapshot();
    }
  }

  @override
  Stream<bool> watchHasUpvoted({
    required String postId,
    required String uid,
  }) async* {
    yield _upvotes.contains('$postId|$uid');
    await for (final _ in _changes.stream) {
      yield _upvotes.contains('$postId|$uid');
    }
  }

  @override
  Future<void> toggleUpvote({
    required String postId,
    required String uid,
  }) async {
    final key = '$postId|$uid';
    final added = _upvotes.add(key);
    if (!added) _upvotes.remove(key);
    _replace(
      postId,
      (p) => p.copyWithCounts(upvoteCount: p.upvoteCount + (added ? 1 : -1)),
    );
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
  }) async {
    _replace(
      postId,
      (p) => p.copyWithStatus(
        status: status,
        assignedTeam: assignedTeam ?? p.assignedTeam,
        progressPercent: progressPercent ?? p.progressPercent,
      ),
    );
  }

  void _replace(String id, Post Function(Post) update) {
    final i = _posts.indexWhere((p) => p.id == id);
    if (i == -1) return;
    _posts[i] = update(_posts[i]);
    _changes.add(null);
  }

  static List<Post> _seed() {
    final now = DateTime.now();
    return [
      Post(
        id: 'p1',
        authorId: 'admin-1',
        authorName: 'Brgy. Captain Office',
        authorRole: UserRole.admin,
        category: PostCategory.emergency,
        priority: PostPriority.critical,
        isPinned: true,
        title: 'Flood warning: Purok 3 and 4 riverside',
        body:
            'Water level at the creek is rising. Residents near the riverbank, '
            'please move to the covered court evacuation center now.',
        purok: 'Purok 3',
        street: 'Riverside Rd.',
        createdAt: now.subtract(const Duration(minutes: 12)),
        upvoteCount: 48,
        commentCount: 9,
      ),
      Post(
        id: 'p2',
        authorId: 'res-7',
        authorName: 'Maria Santos',
        authorRole: UserRole.resident,
        category: PostCategory.infrastructure,
        status: ReportStatus.inProgress,
        assignedTeam: 'Engineering Team B',
        progressPercent: 60,
        title: 'Large pothole on Mabini St.',
        body:
            'Two motorcycles have already slipped here. Near the sari-sari store.',
        imageUrls: const ['https://picsum.photos/seed/pothole/800/450'],
        purok: 'Purok 1',
        street: 'Mabini St.',
        createdAt: now.subtract(const Duration(hours: 5)),
        upvoteCount: 31,
        commentCount: 6,
      ),
      Post(
        id: 'p3',
        authorId: 'admin-2',
        authorName: 'Brgy. Secretary',
        authorRole: UserRole.admin,
        category: PostCategory.meeting,
        priority: PostPriority.high,
        title: 'Barangay Assembly — Saturday 9 AM',
        body:
            'Agenda: 2027 budget, drainage project, and peace & order. '
            'Venue: Barangay Hall.',
        createdAt: now.subtract(const Duration(days: 1)),
        upvoteCount: 22,
        commentCount: 3,
      ),
      Post(
        id: 'p4',
        authorId: 'res-12',
        authorName: 'Jun Dela Cruz',
        authorRole: UserRole.resident,
        category: PostCategory.concern,
        status: ReportStatus.pending,
        title: 'Streetlight out near the chapel',
        body: 'It has been dark for a week. Kids walk home this way.',
        purok: 'Purok 2',
        street: 'Rizal Ave.',
        createdAt: now.subtract(const Duration(days: 2)),
        upvoteCount: 14,
        commentCount: 2,
      ),
      Post(
        id: 'p5',
        authorId: 'res-3',
        authorName: 'Ana Reyes',
        authorRole: UserRole.resident,
        category: PostCategory.infrastructure,
        status: ReportStatus.resolved,
        assignedTeam: 'Drainage Crew',
        progressPercent: 100,
        title: 'Clogged canal behind the market',
        body: 'Cleared by the drainage crew. Thank you!',
        purok: 'Purok 5',
        createdAt: now.subtract(const Duration(days: 4)),
        upvoteCount: 40,
        commentCount: 11,
      ),
      Post(
        id: 'p7',
        authorId: 'res-7',
        authorName: 'Maria Santos',
        authorRole: UserRole.resident,
        category: PostCategory.concern,
        status: ReportStatus.resolved,
        assignedTeam: 'Barangay Tanod',
        progressPercent: 100,
        title: 'Stray dogs near the elementary school',
        body: 'A pack of dogs has been chasing kids at dismissal time.',
        purok: 'Purok 1',
        street: 'Mabini St.',
        createdAt: now.subtract(const Duration(days: 9)),
        upvoteCount: 19,
        commentCount: 5,
      ),
      Post(
        id: 'p6',
        authorId: 'res-9',
        authorName: 'Youth Council',
        authorRole: UserRole.resident,
        category: PostCategory.event,
        title: 'Clean-up drive + basketball league opening',
        body: 'Sunday 6 AM at the covered court. Bring gloves and water!',
        createdAt: now.subtract(const Duration(days: 3)),
        upvoteCount: 27,
        commentCount: 4,
      ),
    ];
  }
}

extension on Post {
  Post copyWithCounts({int? upvoteCount}) => _copy(upvoteCount: upvoteCount);

  Post copyWithStatus({
    required ReportStatus status,
    String? assignedTeam,
    int? progressPercent,
  }) => _copy(
    status: status,
    assignedTeam: assignedTeam,
    progressPercent: progressPercent,
  );

  Post _copy({
    int? upvoteCount,
    ReportStatus? status,
    String? assignedTeam,
    int? progressPercent,
  }) => Post(
    id: id,
    authorId: authorId,
    authorName: authorName,
    authorPhotoUrl: authorPhotoUrl,
    authorRole: authorRole,
    category: category,
    title: title,
    body: body,
    imageUrls: imageUrls,
    purok: purok,
    street: street,
    status: status ?? this.status,
    priority: priority,
    isPinned: isPinned,
    upvoteCount: upvoteCount ?? this.upvoteCount,
    commentCount: commentCount,
    assignedTeam: assignedTeam ?? this.assignedTeam,
    progressPercent: progressPercent ?? this.progressPercent,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
  );
}
