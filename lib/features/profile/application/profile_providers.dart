import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/current_user_provider.dart';
import '../../feed/application/feed_providers.dart';
import '../../feed/domain/post.dart';

final myPostsProvider = StreamProvider<List<Post>>((ref) {
  final uid = ref.watch(currentUserProvider.select((u) => u.uid));
  return ref.watch(feedRepositoryProvider).watchUserPosts(uid);
});

class ProfileStats {
  const ProfileStats({
    required this.reports,
    required this.upvotes,
    required this.resolved,
  });
  final int reports;
  final int upvotes;
  final int resolved;
}

final profileStatsProvider = Provider<ProfileStats?>((ref) {
  final posts = ref.watch(myPostsProvider).value;
  if (posts == null) return null;
  return ProfileStats(
    reports: posts.length,
    upvotes: posts.fold(0, (sum, p) => sum + p.upvoteCount),
    resolved: posts.where((p) => p.status == ReportStatus.resolved).length,
  );
});

enum AppLanguage {
  english('English'),
  filipino('Filipino');

  const AppLanguage(this.label);
  final String label;
}

/// Saved choice only for now; wire to `MaterialApp.locale` once ARB
/// translations exist. Production: persist to `users/{uid}.language`.
class LanguagePref extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguage.english;

  void set(AppLanguage value) => state = value;
}

final languageProvider = NotifierProvider<LanguagePref, AppLanguage>(
  LanguagePref.new,
);
