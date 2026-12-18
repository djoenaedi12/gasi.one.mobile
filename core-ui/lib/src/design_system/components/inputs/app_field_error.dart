import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/components/typography/app_text.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_spacing.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_typography.dart';
import 'app_input_style.dart';

class AppFieldError extends StatelessWidget {
  const AppFieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xxs),
      child: AppText(
        message,
        variant: AppTextVariant.bodySmall,
        tone: AppTextTone.error,
      ),
    );
  }
}

class AppFieldHelper extends StatelessWidget {
  const AppFieldHelper(this.message, {this.maxLines, super.key});

  final String message;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xxs),
      child: AppText(
        message,
        variant: AppTextVariant.bodySmall,
        tone: AppTextTone.muted,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      ),
    );
  }
}

/// Error used inside an [InputDecoration].
///
/// Material aligns decoration errors with the field's content padding. The
/// design system uses labels above the field, so this removes that inset and
/// keeps the error aligned with both the label and the input outline.
class AppInputDecorationError extends StatelessWidget {
  const AppInputDecorationError(
    this.message, {
    this.helperText,
    this.helperMaxLines,
    super.key,
  });

  final String message;
  final String? helperText;
  final int? helperMaxLines;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    // Material 3 adds the outline's label gap to the subtext inset.
    final decorationErrorInset =
        AppInputStyle.contentPadding.start +
        (Theme.of(context).useMaterial3 ? AppInputStyle.gapPadding : 0);

    return Transform.translate(
      offset: Offset(
        direction == TextDirection.ltr
            ? -decorationErrorInset
            : decorationErrorInset,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (helperText case final String helper) ...[
            Text(
              helper,
              maxLines: helperMaxLines,
              overflow: helperMaxLines == null ? null : TextOverflow.ellipsis,
              style: AppTypography.of(context).bodySmall!
                  .copyWith(color: context.appColors.mutedForeground),
            ),
            const SizedBox(height: AppSpacing.xxs),
          ],
          Text(
            message,
            style: AppTypography.of(context).bodySmall!
                .copyWith(color: context.appColors.destructiveText),
          ),
        ],
      ),
    );
  }
}
