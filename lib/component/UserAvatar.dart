import 'package:flutter/material.dart';
import '../models/app_user.dart';

/// Round profile picture: the user's photo, or a default image for their role.
class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final String role;
  final double radius;

  const UserAvatar({super.key, required this.photoUrl, required this.role, this.radius = 50});

  UserAvatar.of(AppUser user, {super.key, this.radius = 50})
      : photoUrl = user.photoUrl,
        role = user.role;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    return CircleAvatar(
      radius: radius,
      backgroundImage: (url != null && url.isNotEmpty)
          ? NetworkImage(url)
          : AssetImage(Roles.defaultAvatar(role)) as ImageProvider,
    );
  }
}
