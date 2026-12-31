import 'package:flutter/material.dart';

import 'online/config.dart';

/// A player's picture in a circle, or the first letter of the name while
/// there is none (or no internet).
class Avatar extends StatelessWidget {
  final String name;

  /// A path in the "avatars" picture store.
  final String? path;
  final double radius;
  const Avatar(this.name, {super.key, this.path, this.radius = 20});

  static String url(String path) =>
      '${OnlineConfig.supabaseUrl}/storage/v1/object/public/avatars/$path';

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: s.primary,
      foregroundColor: s.onPrimary,
      foregroundImage: path == null || !OnlineConfig.accounts ? null : NetworkImage(url(path!)),
      onForegroundImageError: path == null || !OnlineConfig.accounts ? null : (_, _) {},
      child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: radius * .9)),
    );
  }
}
