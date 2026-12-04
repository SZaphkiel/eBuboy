import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_user.dart';

/// Demo session. In production, replace with a provider built from
/// `FirebaseAuth.instance.idTokenChanges()` that reads the `role` custom
/// claim from `getIdTokenResult()` — never trust a role the client sets.
class CurrentUser extends Notifier<AppUser> {
  @override
  AppUser build() => const AppUser(
        uid: 'demo-resident',
        displayName: 'Demo Resident',
        role: UserRole.resident,
        purok: 'Purok 1',
      );

  /// Demo-only switch to preview the admin experience.
  void toggleRole() {
    state = state.isAdmin
        ? build()
        : const AppUser(uid: 'demo-admin', displayName: 'Brgy. Kagawad', role: UserRole.admin);
  }
}

final currentUserProvider = NotifierProvider<CurrentUser, AppUser>(CurrentUser.new);
