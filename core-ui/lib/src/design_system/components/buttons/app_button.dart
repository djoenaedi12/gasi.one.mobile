import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_spacing.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_semantic_colors.dart';
import '../../foundations/app_typography.dart';

enum AppButtonVariant {
  primary,
  secondary,
  destructive,
  outline,
  neutralOutline,
  ghost,
  link,
  destructiveOutline,
  successOutline,
}

class AppButton extends StatelessWidget {
  const AppButton.primary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
    this.expand = false,
    this.padding,
    this.compact = false,
    super.key,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
    this.expand = false,
    this.padding,
    super.key,
  }) : variant = AppButtonVariant.secondary,
       compact = false;

  const AppButton.destructive({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
    this.expand = false,
    this.padding,
    super.key,
  }) : variant = AppButtonVariant.destructive,
       compact = false;

  const AppButton.destructiveOutline({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
    this.expand = false,
    this.padding,
    this.compact = false,
    super.key,
  }) : variant = AppButtonVariant.destructiveOutline;

  const AppButton.successOutline({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
    this.expand = false,
    this.padding,
    this.compact = false,
    super.key,
  }) : variant = AppButtonVariant.successOutline;

  const AppButton.outline({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
    this.expand = false,
    this.padding,
    this.compact = false,
    super.key,
  }) : variant = AppButtonVariant.outline;

  const AppButton.neutralOutline({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
    this.expand = false,
    this.padding,
    this.compact = false,
    super.key,
  }) : variant = AppButtonVariant.neutralOutline;

  const AppButton.ghost({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
    this.expand = false,
    this.padding,
    this.compact = false,
    super.key,
  }) : variant = AppButtonVariant.ghost;

  const AppButton.link({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
    this.expand = false,
    this.padding,
    this.compact = false,
    super.key,
  }) : variant = AppButtonVariant.link;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconAlignment iconAlignment;
  final bool isLoading;
  final bool expand;
  final EdgeInsetsGeometry? padding;
  final bool compact;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final callback = isLoading ? null : onPressed;
    final child = _ButtonContent(
      label: label,
      icon: icon,
      iconAlignment: iconAlignment,
      isLoading: isLoading,
    );

    final style = _style(context);
    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.secondary => FilledButton.tonal(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.destructive => FilledButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.outline ||
      AppButtonVariant.neutralOutline ||
      AppButtonVariant.destructiveOutline ||
      AppButtonVariant.successOutline => OutlinedButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.ghost => TextButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.link => TextButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
    };

    return Semantics(
      label: label,
      button: true,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }

  ButtonStyle _style(BuildContext context) {
    final colors = context.appColors;
    final compactLink = compact && variant == AppButtonVariant.link;
    final filled = switch (variant) {
      AppButtonVariant.primary ||
      AppButtonVariant.secondary ||
      AppButtonVariant.destructive => true,
      _ => false,
    };
    final (background, foreground) = switch (variant) {
      AppButtonVariant.primary => (colors.primary, colors.primaryForeground),
      AppButtonVariant.secondary => (
        colors.secondary,
        colors.secondaryForeground,
      ),
      AppButtonVariant.destructive => (
        colors.destructive,
        colors.destructiveForeground,
      ),
      AppButtonVariant.destructiveOutline => (
        Colors.transparent,
        colors.destructiveText,
      ),
      AppButtonVariant.successOutline => (
        Colors.transparent,
        context.semanticColors.onSuccessContainer,
      ),
      AppButtonVariant.link => (
        Colors.transparent,
        compactLink ? colors.primary : colors.link,
      ),
      AppButtonVariant.neutralOutline => (
        Colors.transparent,
        colors.foreground,
      ),
      _ => (Colors.transparent, colors.primary),
    };
    final borderColor = switch (variant) {
      AppButtonVariant.outline ||
      AppButtonVariant.neutralOutline => colors.border,
      AppButtonVariant.destructiveOutline ||
      AppButtonVariant.successOutline => foreground,
      _ => null,
    };
    final disabledBackground = filled
        ? Color.alphaBlend(
            colors.foreground.withValues(alpha: 0.12),
            colors.background,
          )
        : Colors.transparent;
    final disabledForeground = colors.foreground.withValues(alpha: 0.38);
    final loadingBackground = variant == AppButtonVariant.secondary
        ? background
        : Color.alphaBlend(
            background.withValues(alpha: 0.78),
            colors.background,
          );
    final textStyle = AppTypography.of(context).labelLarge!.copyWith(
      decoration: variant == AppButtonVariant.link && !compactLink
          ? TextDecoration.underline
          : TextDecoration.none,
    );

    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        compactLink ? Size.zero : Size(0, compact ? 44 : 50),
      ),
      tapTargetSize: compactLink ? MaterialTapTargetSize.shrinkWrap : null,
      padding: WidgetStatePropertyAll(
        padding ??
            (compactLink
                ? const EdgeInsets.symmetric(vertical: AppSpacing.xxs)
                : compact
                ? const EdgeInsets.symmetric(
                    horizontal: AppSpacing.controlInset,
                    vertical: AppSpacing.xs,
                  )
                : const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  )),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStateProperty.resolveWith(
        (states) => textStyle.copyWith(
          decorationColor: states.contains(WidgetState.disabled) && !isLoading
              ? disabledForeground
              : foreground,
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (!states.contains(WidgetState.disabled)) return background;
        if (isLoading) return filled ? loadingBackground : Colors.transparent;
        return disabledBackground;
      }),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) && !isLoading
            ? disabledForeground
            : foreground,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) && !isLoading
            ? disabledForeground
            : foreground,
      ),
      side: WidgetStateProperty.resolveWith(
        (states) => borderColor != null
            ? BorderSide(
                color: states.contains(WidgetState.disabled) && !isLoading
                    ? disabledForeground
                    : borderColor,
              )
            : BorderSide.none,
      ),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return Colors.transparent;
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.focused)) {
          return foreground.withValues(alpha: 0.12);
        }
        if (states.contains(WidgetState.hovered)) {
          return foreground.withValues(alpha: 0.08);
        }
        return Colors.transparent;
      }),
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.icon,
    required this.iconAlignment,
    required this.isLoading,
  });

  final String label;
  final IconData? icon;
  final IconAlignment iconAlignment;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        if (isLoading)
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: DefaultTextStyle.of(context).style.color,
            ),
          )
        else if (icon != null && iconAlignment == IconAlignment.start)
          Icon(icon, size: 18),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        if (!isLoading && icon != null && iconAlignment == IconAlignment.end)
          Icon(icon, size: 18),
      ],
    );
  }
}
