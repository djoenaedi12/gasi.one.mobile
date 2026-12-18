import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';

enum AppInitialAvatarVariant { muted, primary, accent }

/// A token-based avatar for a person's name or username.
class AppInitialAvatar extends StatelessWidget {
  const AppInitialAvatar({
    required this.name,
    this.size = 40,
    this.initialCount = 2,
    this.variant = AppInitialAvatarVariant.muted,
    super.key,
  }) : assert(initialCount > 0),
       assert(size > 0);

  static final _nameSeparator = RegExp(r'\s+');

  final String name;
  final double size;
  final int initialCount;
  final AppInitialAvatarVariant variant;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(_nameSeparator)
        .where((part) => part.isNotEmpty)
        .take(initialCount)
        .map((part) => part.characters.first.toUpperCase())
        .join();
    final colors = context.appColors;
    final (background, foreground) = switch (variant) {
      AppInitialAvatarVariant.muted => (
        colors.muted,
        colors.secondaryForeground,
      ),
      AppInitialAvatarVariant.primary => (
        colors.primary,
        colors.primaryForeground,
      ),
      AppInitialAvatarVariant.accent => (colors.accent, colors.primary),
    };
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: background,
        foregroundColor: foreground,
        child: initials.isEmpty
            ? const Icon(Icons.person_outline)
            : FittedBox(fit: BoxFit.scaleDown, child: Text(initials)),
      ),
    );
  }
}
