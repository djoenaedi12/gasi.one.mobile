import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../foundations/app_colors.dart';

class AppSkeleton extends StatelessWidget {
  const AppSkeleton({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Skeletonizer(
      enabled: enabled,
      enableSwitchAnimation: true,
      effect: ShimmerEffect(
        baseColor: colors.borderSubtle,
        highlightColor: Color.alphaBlend(
          colors.card.withValues(alpha: 0.7),
          colors.borderSubtle,
        ),
      ),
      child: child,
    );
  }
}
