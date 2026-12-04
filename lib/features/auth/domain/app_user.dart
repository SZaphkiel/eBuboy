import 'package:flutter/foundation.dart';

enum UserRole {
  resident('resident'),
  admin('admin');

  const UserRole(this.id);
  final String id;

  static UserRole fromId(String? id) =>
      id == admin.id ? UserRole.admin : UserRole.resident;
}

@immutable
class AppUser {
  const AppUser({
    required this.uid,
    required this.displayName,
    required this.role,
    this.purok,
  });

  final String uid;
  final String displayName;

  /// Read from the Firebase Auth custom claim `role` (source of truth),
  /// mirrored in `users/{uid}.role` for display only.
  final UserRole role;
  final String? purok;

  bool get isAdmin => role == UserRole.admin;
}
