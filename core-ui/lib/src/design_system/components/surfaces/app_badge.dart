import 'package:flutter/material.dart';

import '../../foundations/app_radius.dart';
import '../../foundations/app_typography.dart';

/// Compact status label using colors supplied by the active design tokens.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      child: Text(
        label,
        style: AppTypography.of(context).labelMedium
            ?.copyWith(color: foregroundColor),
      ),
    ),
  );
}
