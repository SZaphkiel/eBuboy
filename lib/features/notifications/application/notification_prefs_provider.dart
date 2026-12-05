import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../feed/domain/post.dart';

/// Which categories the user wants pushed. Emergencies are not in the map:
/// critical alerts always go out to everyone.
///
/// Production: persist to `users/{uid}.notificationPrefs` and call
/// `FirebaseMessaging.instance.subscribeToTopic('cat_<id>')` /
/// `unsubscribeFromTopic` when a switch changes.
class NotificationPrefs extends Notifier<Map<PostCategory, bool>> {
  static const optional = [
    PostCategory.meeting,
    PostCategory.event,
    PostCategory.infrastructure,
    PostCategory.concern,
  ];

  @override
  Map<PostCategory, bool> build() => {
    PostCategory.meeting: true,
    PostCategory.event: true,
    PostCategory.infrastructure: true,
    PostCategory.concern: false,
  };

  void set(PostCategory category, bool enabled) {
    if (!optional.contains(category)) return;
    state = {...state, category: enabled};
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefs, Map<PostCategory, bool>>(
      NotificationPrefs.new,
    );
