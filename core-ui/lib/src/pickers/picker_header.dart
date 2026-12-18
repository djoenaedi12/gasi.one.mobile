import 'package:flutter/material.dart';

import '../design_system/components/dialogs/app_dialog.dart';
import '../design_system/foundations/app_spacing.dart';

/// Shared header for the dialog and bottom-sheet picker containers.
class PickerHeader extends StatelessWidget {
  const PickerHeader({super.key, this.title}) : topPadding = 0;

  const PickerHeader.dialog({super.key, this.title})
    : topPadding = AppSpacing.sm;

  final String? title;
  final double topPadding;

  @override
  Widget build(BuildContext context) => AppDialogHeader(
    title: title,
    padding: EdgeInsets.only(
      left: AppSpacing.lg,
      right: AppSpacing.xs,
      bottom: AppSpacing.xs,
      top: topPadding,
    ),
  );
}
