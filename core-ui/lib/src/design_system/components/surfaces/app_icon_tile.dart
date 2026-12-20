import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';

/// Accent surface for a decorative or leading icon.
class AppIconTile extends StatelessWidget {
  const AppIconTile({
    required this.icon,
    this.size = 72,
    this.iconSize = 32,
    this.radius = AppRadius.xl,
    this.backgroundColor,
    this.foregroundColor,
    super.key,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor ?? colors.accent,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Icon(
          icon,
          color: foregroundColor ?? colors.primary,
          size: iconSize,
        ),
      ),
    );
  }
}
