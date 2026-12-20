import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';
import '../../foundations/app_spacing.dart';

/// Standard flat, outlined application card.
///
/// Use [onTap] for an interactive card so the ink response is clipped to the
/// shared shape. Set [padding] to zero when the child owns its own insets.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.margin = EdgeInsets.zero,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      side: BorderSide(color: colors.border),
    );
    final content = Padding(padding: padding, child: child);

    return Card(
      margin: margin,
      color: colors.card,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, customBorder: shape, child: content),
    );
  }
}

/// The same card surface for a lazily built sliver inside a scroll view.
class AppSliverCard extends StatelessWidget {
  const AppSliverCard({
    required this.sliver,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    super.key,
  });

  final Widget sliver;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      sliver: SliverPadding(padding: padding, sliver: sliver),
    );
  }
}
