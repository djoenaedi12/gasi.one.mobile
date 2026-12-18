import 'package:flutter/material.dart';

import '../../foundations/app_radius.dart';
import '../../foundations/app_semantic_colors.dart';
import '../../foundations/app_spacing.dart';
import '../typography/app_text.dart';

/// A warning notice that can contain rich, feature-specific content.
class AppWarningBanner extends StatelessWidget {
  const AppWarningBanner({
    required this.title,
    required this.child,
    this.onDismiss,
    super.key,
  });

  final String title;
  final Widget child;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.warningContainer,
        border: Border.all(color: colors.warning),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Icon(Icons.warning_amber_rounded, color: colors.warning),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  variant: AppTextVariant.label,
                  tone: AppTextTone.warning,
                ),
                child,
              ],
            ),
          ),
          if (onDismiss != null)
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: onDismiss,
              icon: Icon(
                Icons.close,
                color: colors.onWarningContainer,
                size: 18,
              ),
            ),
        ],
      ),
    );
  }
}
