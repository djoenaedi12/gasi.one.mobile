import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';
import '../../foundations/app_spacing.dart';
import '../typography/app_text.dart';

/// Generic dialog surface composed from header, body, and optional footer.
class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.header,
    required this.body,
    this.footer,
    this.maxWidth = 480,
    this.borderRadius = AppRadius.xl,
    this.insetPadding = const EdgeInsets.all(AppSpacing.md),
    super.key,
  });

  final Widget header;
  final Widget body;
  final Widget? footer;
  final double maxWidth;
  final double borderRadius;
  final EdgeInsets insetPadding;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: insetPadding,
      backgroundColor: context.appColors.popover,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            header,
            const AppDialogDivider(),
            Flexible(child: body),
            if (footer case final Widget footer) footer,
          ],
        ),
      ),
    );
  }
}

/// Standard dialog header with a title and close action.
class AppDialogHeader extends StatelessWidget {
  const AppDialogHeader({
    required this.title,
    this.leading,
    this.subtitle,
    this.onClose,
    this.actions = const [],
    this.padding = const EdgeInsets.fromLTRB(20, 16, 12, 8),
    super.key,
  });

  final String? title;
  final Widget? leading;
  final String? subtitle;
  final VoidCallback? onClose;
  final List<Widget> actions;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (leading case final widget?) ...[
            widget,
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title case final text?)
                  AppText(text, variant: AppTextVariant.title),
                if (subtitle case final text? when text.trim().isNotEmpty)
                  AppText(
                    text,
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
              ],
            ),
          ),
          ...actions,
          AppDialogCloseButton(onPressed: onClose),
        ],
      ),
    );
  }
}

/// Standard separator between dialog sections.
class AppDialogDivider extends StatelessWidget {
  const AppDialogDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: context.appColors.border);
}

/// Title for confirmations with explicit actions in the dialog body.
class AppConfirmationHeader extends StatelessWidget {
  const AppConfirmationHeader({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        header: true,
        child: AppText(title, variant: AppTextVariant.titleLarge),
      ),
    ),
  );
}

/// Shared close action for dialog headers.
class AppDialogCloseButton extends StatelessWidget {
  const AppDialogCloseButton({this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
    onPressed: onPressed ?? () => Navigator.of(context).pop(),
    icon: const Icon(Icons.close),
  );
}
