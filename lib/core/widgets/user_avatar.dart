import 'package:flutter/material.dart';

import '../../features/auth/domain/app_user.dart';

/// Round avatar: photo if available, otherwise initials on a gradient
/// (blue for officials, warm for residents).
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.size = 40,
    this.ring = false,
  });

  final AppUser user;
  final double size;

  /// White ring + shadow, for use on coloured headers.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final gradient = user.isAdmin
        ? const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF60A5FA)])
        : const LinearGradient(
            colors: [Color(0xFFFF8A3D), Color(0xFFFFB86B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring ? size * 0.05 : 0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: ring
            ? const [
                BoxShadow(
                  color: Color(0x1F101828),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: gradient,
          image: user.photoUrl != null
              ? DecorationImage(
                  image: NetworkImage(user.photoUrl!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        alignment: Alignment.center,
        child: user.photoUrl != null
            ? null
            : Text(
                user.initials,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.36,
                ),
              ),
      ),
    );
  }
}
