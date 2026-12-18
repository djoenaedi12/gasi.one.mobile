import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/components/buttons/app_button.dart';
import 'package:gasione_core_ui/src/design_system/components/typography/app_text.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_semantic_colors.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_spacing.dart';

import '../components/dialogs/app_dialog.dart';
import '../foundations/app_colors.dart';

enum AppResultStatus { success, failure }

/// Result presentation with no Scaffold, scrolling, or navigation.
/// Page and modal wrappers own the viewport; callers own action callbacks.
class AppResultContent extends StatelessWidget {
  const AppResultContent({
    required this.status,
    required this.title,
    required this.message,
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.compact = false,
    this.showDivider = true,
    super.key,
  }) : assert(
         (secondaryActionLabel == null && onSecondaryAction == null) ||
             (secondaryActionLabel != null && onSecondaryAction != null),
         'secondaryActionLabel and onSecondaryAction must both be provided.',
       );

  final AppResultStatus status;
  final String title;
  final String message;
  final String primaryActionLabel;
  final VoidCallback onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final bool compact;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final semanticColors = context.semanticColors;
    final isSuccess = status == AppResultStatus.success;
    final accentColor = isSuccess
        ? semanticColors.onSuccessContainer
        : colors.destructiveText;
    final containerColor = isSuccess
        ? semanticColors.successContainer
        : colors.destructiveSoft;

    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: compact ? 54 : 88,
            height: compact ? 54 : 88,
            decoration: BoxDecoration(
              color: containerColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isSuccess ? Icons.check_rounded : Icons.close_rounded,
              color: accentColor,
              size: compact ? 20 : 48,
            ),
          ),
        ),
        SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
        AppText(
          title,
          textAlign: TextAlign.center,
          variant: compact
              ? AppTextVariant.titleLarge
              : AppTextVariant.headingMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppText(
          message,
          textAlign: TextAlign.center,
          tone: isSuccess ? AppTextTone.muted : AppTextTone.error,
        ),
      ],
    );
    final actions = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton.primary(
          label: primaryActionLabel,
          onPressed: onPrimaryAction,
          expand: true,
          compact: compact,
        ),
        if (secondaryActionLabel != null && onSecondaryAction != null) ...[
          const SizedBox(height: AppSpacing.xs),
          AppButton.ghost(
            label: secondaryActionLabel!,
            onPressed: onSecondaryAction,
            expand: true,
          ),
        ],
      ],
    );

    if (compact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              AppSpacing.lg,
              20,
              AppSpacing.xs,
            ),
            child: details,
          ),
          if (showDivider) const AppDialogDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: AppSpacing.md,
            ),
            child: actions,
          ),
        ],
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                showDivider ? AppSpacing.md : 0,
              ),
              child: details,
            ),
            if (showDivider) const AppDialogDivider(),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                showDivider ? AppSpacing.md : AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: actions,
            ),
          ],
        ),
      ),
    );
  }
}
