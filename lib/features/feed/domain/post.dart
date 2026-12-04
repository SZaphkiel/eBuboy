import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../auth/domain/app_user.dart';

/// Feed categories. `id` is what is stored in Firestore — never rename it.
enum PostCategory {
  emergency('emergency', 'Emergency / Accident', 'Emergency', Icons.warning_amber_rounded),
  meeting('meeting', 'Barangay Meeting', 'Meeting', Icons.groups_rounded),
  event('event', 'Community Event', 'Event', Icons.celebration_rounded),
  infrastructure('infrastructure', 'Infrastructure / Repair', 'Repairs', Icons.construction_rounded),
  concern('concern', 'General Concern', 'Concern', Icons.chat_bubble_outline_rounded);

  const PostCategory(this.id, this.label, this.shortLabel, this.icon);

  final String id;
  final String label;

  /// Compact label for chips and tags.
  final String shortLabel;
  final IconData icon;

  /// Categories whose posts enter the status-tracking pipeline.
  bool get isTrackable => this == emergency || this == infrastructure || this == concern;

  static PostCategory fromId(String? id) =>
      values.firstWhere((c) => c.id == id, orElse: () => PostCategory.concern);
}

/// Resolution status for trackable reports (null for meetings/events).
enum ReportStatus {
  pending('pending', 'Pending'),
  inProgress('in_progress', 'In Progress'),
  resolved('resolved', 'Resolved');

  const ReportStatus(this.id, this.label);

  final String id;
  final String label;

  static ReportStatus? fromId(String? id) {
    if (id == null) return null;
    for (final s in values) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// Drives push-notification fan-out: `critical` bypasses user preferences.
enum PostPriority {
  normal('normal'),
  high('high'),
  critical('critical');

  const PostPriority(this.id);
  final String id;

  static PostPriority fromId(String? id) =>
      values.firstWhere((p) => p.id == id, orElse: () => PostPriority.normal);
}

@immutable
class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorRole,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAt,
    this.authorPhotoUrl,
    this.imageUrls = const [],
    this.purok,
    this.street,
    this.status,
    this.priority = PostPriority.normal,
    this.isPinned = false,
    this.upvoteCount = 0,
    this.commentCount = 0,
    this.assignedTeam,
    this.progressPercent,
    this.updatedAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String? authorPhotoUrl;

  /// Denormalized at write time so the feed never needs a user lookup.
  /// Security rules guarantee only admins can write `admin` here.
  final UserRole authorRole;

  final PostCategory category;
  final String title;
  final String body;
  final List<String> imageUrls;
  final String? purok;
  final String? street;
  final ReportStatus? status;
  final PostPriority priority;
  final bool isPinned;
  final int upvoteCount;
  final int commentCount;

  /// Denormalized from the latest StatusUpdate for the tracker chip.
  final String? assignedTeam;
  final int? progressPercent;

  final DateTime createdAt;
  final DateTime? updatedAt;

  bool get isOfficial => authorRole == UserRole.admin;

  String? get locationLabel {
    final parts = [
      if (purok != null && purok!.isNotEmpty) purok!,
      if (street != null && street!.isNotEmpty) street!,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  factory Post.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final location = (d['location'] as Map<String, dynamic>?) ?? const {};
    return Post(
      id: doc.id,
      authorId: d['authorId'] as String? ?? '',
      authorName: d['authorName'] as String? ?? 'Unknown',
      authorPhotoUrl: d['authorPhotoUrl'] as String?,
      authorRole: UserRole.fromId(d['authorRole'] as String?),
      category: PostCategory.fromId(d['category'] as String?),
      title: d['title'] as String? ?? '',
      body: d['body'] as String? ?? '',
      imageUrls: List<String>.from(d['imageUrls'] as List? ?? const []),
      purok: location['purok'] as String?,
      street: location['street'] as String?,
      status: ReportStatus.fromId(d['status'] as String?),
      priority: PostPriority.fromId(d['priority'] as String?),
      isPinned: d['isPinned'] as bool? ?? false,
      upvoteCount: (d['upvoteCount'] as num?)?.toInt() ?? 0,
      commentCount: (d['commentCount'] as num?)?.toInt() ?? 0,
      assignedTeam: d['assignedTeam'] as String?,
      progressPercent: (d['progressPercent'] as num?)?.toInt(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Payload for a *new* post. Counters, pin and status changes are
  /// server/admin-owned and are not written from here.
  Map<String, dynamic> toCreateMap() => {
        'authorId': authorId,
        'authorName': authorName,
        'authorPhotoUrl': authorPhotoUrl,
        'authorRole': authorRole.id,
        'category': category.id,
        'title': title,
        'body': body,
        'imageUrls': imageUrls,
        'location': {'purok': purok, 'street': street},
        'status': category.isTrackable ? ReportStatus.pending.id : null,
        'priority': priority.id,
        'isPinned': false,
        'moderation': 'visible',
        'upvoteCount': 0,
        'commentCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
