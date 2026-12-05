import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_user.dart';

const _demoResident = AppUser(
  uid: 'res-7',
  displayName: 'Maria Santos',
  role: UserRole.resident,
  purok: 'Purok 1',
  street: 'Mabini St.',
);

const _demoAdmin = AppUser(
  uid: 'demo-admin',
  displayName: 'Ramon Villanueva',
  role: UserRole.admin,
  position: 'Barangay Kagawad',
  purok: 'Purok 2',
);

/// Demo session. In production, replace with a provider built from
/// `FirebaseAuth.instance.idTokenChanges()` that reads the `role` custom
/// claim from `getIdTokenResult()` and the profile from `users/{uid}` —
/// never trust a role the client sets.
class CurrentUser extends Notifier<AppUser> {
  @override
  AppUser build() => _demoResident;

  /// Demo-only switch to preview the admin experience.
  void toggleRole() => state = state.isAdmin ? _demoResident : _demoAdmin;

  /// Production: write `displayName`, `purok`, `street` to `users/{uid}`
  /// (allowed by firestore.rules) and let the stream update `state`.
  void updateProfile({
    required String displayName,
    required String purok,
    String? street,
  }) {
    state = state.copyWith(
      displayName: displayName,
      purok: purok,
      street: street,
    );
  }

  /// Production: `FirebaseAuth.instance.signOut()` and remove this
  /// device's FCM token from `users/{uid}.fcmTokens`.
  void signOut() => state = build();
}

final currentUserProvider = NotifierProvider<CurrentUser, AppUser>(
  CurrentUser.new,
);
