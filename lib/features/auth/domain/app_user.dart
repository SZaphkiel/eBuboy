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
    this.street,
    this.photoUrl,
    this.position,
  });

  final String uid;
  final String displayName;

  /// Read from the Firebase Auth custom claim `role` (source of truth),
  /// mirrored in `users/{uid}.role` for display only.
  final UserRole role;
  final String? purok;
  final String? street;
  final String? photoUrl;

  /// Official title for admins, e.g. "Barangay Kagawad".
  final String? position;

  bool get isAdmin => role == UserRole.admin;

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  AppUser copyWith({String? displayName, String? purok, String? street}) =>
      AppUser(
        uid: uid,
        displayName: displayName ?? this.displayName,
        role: role,
        purok: purok ?? this.purok,
        street: street ?? this.street,
        photoUrl: photoUrl,
        position: position,
      );
}
