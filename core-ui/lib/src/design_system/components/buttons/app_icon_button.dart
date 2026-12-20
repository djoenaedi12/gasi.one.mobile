import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';

enum AppIconButtonVariant { primary, secondary, outline, ghost }

class AppIconButton extends StatelessWidget {
  const AppIconButton.primary({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    this.size = 48,
    this.iconSize = 22,
    super.key,
  }) : variant = AppIconButtonVariant.primary;

  const AppIconButton.secondary({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    this.size = 48,
    this.iconSize = 22,
    super.key,
  }) : variant = AppIconButtonVariant.secondary;

  const AppIconButton.outline({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    this.size = 48,
    this.iconSize = 22,
    super.key,
  }) : variant = AppIconButtonVariant.outline;

  const AppIconButton.ghost({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    this.size = 48,
    this.iconSize = 22,
    super.key,
  }) : variant = AppIconButtonVariant.ghost;

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;
  final double size;
  final double iconSize;
  final AppIconButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (background, foreground, border) = selected
        ? (colors.accent, colors.primary, colors.primary)
        : switch (variant) {
            AppIconButtonVariant.primary => (
              colors.primary,
              colors.primaryForeground,
              Colors.transparent,
            ),
            AppIconButtonVariant.secondary => (
              colors.secondary,
              colors.secondaryForeground,
              Colors.transparent,
            ),
            AppIconButtonVariant.outline => (
              colors.card,
              colors.mutedForeground,
              colors.border,
            ),
            AppIconButtonVariant.ghost => (
              Colors.transparent,
              colors.primary,
              Colors.transparent,
            ),
          };
    final disabledForeground = colors.foreground.withValues(alpha: 0.38);
    final enabled = onPressed != null;
    final ghost = variant == AppIconButtonVariant.ghost;
    final disabledBackground = ghost
        ? Colors.transparent
        : colors.muted.withValues(alpha: 0.5);
    final disabledBorder = ghost ? Colors.transparent : colors.border;
    final resolvedBackground = enabled ? background : disabledBackground;
    final resolvedForeground = enabled ? foreground : disabledForeground;
    final resolvedBorder = enabled ? border : disabledBorder;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      side: BorderSide(color: resolvedBorder),
    );

    return Material(
      color: resolvedBackground,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: iconSize),
        tooltip: tooltip,
        color: resolvedForeground,
        disabledColor: disabledForeground,
        style: ButtonStyle(
          fixedSize: WidgetStatePropertyAll(Size.square(size)),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          shape: WidgetStatePropertyAll(shape),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return Colors.transparent;
            }
            if (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.focused)) {
              return resolvedForeground.withValues(alpha: 0.12);
            }
            if (states.contains(WidgetState.hovered)) {
              return resolvedForeground.withValues(alpha: 0.08);
            }
            return Colors.transparent;
          }),
        ),
      ),
    );
  }
}
