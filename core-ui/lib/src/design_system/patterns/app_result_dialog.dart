import 'package:flutter/material.dart';

import '../foundations/app_colors.dart';
import '../foundations/app_radius.dart';
import '../foundations/app_spacing.dart';
import 'app_result_content.dart';

/// Centered result modal. Actions use the builder's dialog context to return
/// a typed result; dismissing without an action returns null.
abstract final class AppResultDialog {
  static Future<T?> show<T>(
    BuildContext context, {
    required AppResultContent Function(BuildContext) builder,
    bool barrierDismissible = true,
  }) => showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: AppColors.scrim,
    builder: (context) {
      final content = builder(context);
      return Dialog(
        backgroundColor: context.appColors.popover,
        surfaceTintColor: Colors.transparent,
        alignment: Alignment.center,
        constraints: BoxConstraints(maxWidth: content.compact ? 352 : 520),
        insetPadding: EdgeInsets.all(
          content.compact ? AppSpacing.md : AppSpacing.lg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(child: content),
      );
    },
  );
}
