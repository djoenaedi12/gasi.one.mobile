import 'package:flutter/material.dart';

import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_spacing.dart';

class RequestActionBar extends StatelessWidget {
  const RequestActionBar({super.key, required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appColors.card,
    shape: Border(top: BorderSide(color: context.appColors.border)),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.md,
      ),
      child: actions.length <= 2
          ? Row(
              spacing: AppSpacing.sm,
              children: [for (final action in actions) Expanded(child: action)],
            )
          : Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: actions,
            ),
    ),
  );
}
