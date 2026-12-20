import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_spacing.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_typography.dart';

class AppLabel extends StatelessWidget {
  const AppLabel({
    required this.text,
    this.requiredIndicator = false,
    this.tooltip,
    this.trailing,
    super.key,
  });

  final String text;
  final bool requiredIndicator;
  final String? tooltip;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final labelStyle = AppTypography.of(context).labelLarge!;
    final label = Text.rich(
      TextSpan(
        text: text,
        children: [
          if (requiredIndicator)
            TextSpan(
              text: ' *',
              style: labelStyle.copyWith(color: colors.destructiveText),
            ),
        ],
      ),
      style: labelStyle,
    );

    if (tooltip == null && trailing == null) {
      return label;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: label),
        if (tooltip case final String message) ...[
          const SizedBox(width: AppSpacing.xs),
          Tooltip(
            message: message,
            triggerMode: TooltipTriggerMode.tap,
            child: Icon(
              Icons.help_outline,
              size: 18,
              color: AppColors.tooltipIcon,
            ),
          ),
        ],
        if (trailing case final Widget trailingWidget) ...[
          const SizedBox(width: AppSpacing.xs),
          trailingWidget,
        ],
      ],
    );
  }
}
