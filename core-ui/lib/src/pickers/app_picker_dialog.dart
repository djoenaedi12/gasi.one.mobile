import 'package:flutter/material.dart';

import '../design_system/components/dialogs/app_dialog.dart';
import '../design_system/foundations/app_colors.dart';
import '../design_system/foundations/app_radius.dart';
import '../design_system/foundations/app_spacing.dart';
import 'picker_header.dart';

/// Centered, keyboard-aware container for picker content with its own list.
/// Content returns a typed selection through Navigator.pop(dialogContext, value).
abstract final class AppPickerDialog {
  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    bool shrinkWrap = false,
  }) => showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: AppColors.scrim,
    builder: (context) => Dialog(
      backgroundColor: context.appColors.popover,
      surfaceTintColor: Colors.transparent,
      alignment: Alignment.center,
      constraints: const BoxConstraints(maxWidth: 520, maxHeight: 600),
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      clipBehavior: Clip.antiAlias,
      child: FractionallySizedBox(
        heightFactor: shrinkWrap ? null : 0.85,
        child: Column(
          mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
          children: [
            PickerHeader.dialog(title: title),
            const AppDialogDivider(),
            Flexible(
              fit: shrinkWrap ? FlexFit.loose : FlexFit.tight,
              child: builder(context),
            ),
          ],
        ),
      ),
    ),
  );
}
