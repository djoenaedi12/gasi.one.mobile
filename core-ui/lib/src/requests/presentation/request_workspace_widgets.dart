import 'package:flutter/material.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/buttons/app_icon_button.dart';
import '../../design_system/components/feedback/app_skeleton.dart';
import '../../design_system/components/inputs/app_checkbox_theme.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/foundations/app_typography.dart';
import '../localization/request_localizations.dart';

class RequestWorkspaceListSkeleton extends StatelessWidget {
  const RequestWorkspaceListSkeleton({
    required this.itemBuilder,
    this.itemCount = 4,
    super.key,
  });

  final WidgetBuilder itemBuilder;
  final int itemCount;

  @override
  Widget build(BuildContext context) => AppSkeleton(
    child: Column(
      children: [
        for (var index = 0; index < itemCount; index++) itemBuilder(context),
      ],
    ),
  );
}

class RequestWorkspaceMoreFiltersButton extends StatelessWidget {
  const RequestWorkspaceMoreFiltersButton({
    required this.active,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final bool active;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      AppIconButton.outline(
        onPressed: onPressed,
        icon: Icons.tune,
        tooltip: tooltip,
        selected: active,
      ),
      if (active)
        Positioned(
          right: 7,
          top: 7,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.appColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: context.appColors.card, width: 1.5),
            ),
            child: const SizedBox.square(dimension: 8),
          ),
        ),
    ],
  );
}

class RequestWorkspacePrimaryActionBar extends StatelessWidget {
  const RequestWorkspacePrimaryActionBar({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.appColors.card,
      border: Border(top: BorderSide(color: context.appColors.border)),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.all(AppSpacing.md),
      child: AppButton.primary(
        label: label,
        icon: icon,
        expand: true,
        onPressed: onPressed,
      ),
    ),
  );
}

class RequestWorkspaceSelectionBar extends StatelessWidget {
  const RequestWorkspaceSelectionBar({
    required this.selectedCount,
    required this.allSelected,
    required this.onToggleAll,
    required this.onCancel,
    super.key,
  });

  final int selectedCount;
  final bool allSelected;
  final VoidCallback? onToggleAll;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    final typography = AppTypography.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        end: AppSpacing.md,
        bottom: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: AppCheckboxTheme(
              child: CheckboxListTile(
                value: allSelected
                    ? true
                    : selectedCount == 0
                    ? false
                    : null,
                tristate: true,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                horizontalTitleGap: AppSpacing.xs,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onChanged: onToggleAll == null ? null : (_) => onToggleAll!(),
                title: Text(strings.selectAll, style: typography.labelLarge),
                subtitle: Text(
                  strings.selected(selectedCount),
                  style: typography.bodySmall?.copyWith(
                    color: context.appColors.mutedForeground,
                  ),
                ),
              ),
            ),
          ),
          AppButton.ghost(
            label: strings.cancel,
            onPressed: onCancel,
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.sm,
              top: AppSpacing.sm,
              bottom: AppSpacing.sm,
            ),
          ),
        ],
      ),
    );
  }
}

class RequestWorkspaceBulkActionBar extends StatelessWidget {
  const RequestWorkspaceBulkActionBar({
    required this.busy,
    required this.hasSelection,
    required this.rejectLabel,
    required this.approveLabel,
    required this.onReject,
    required this.onApprove,
    super.key,
  });

  final bool busy;
  final bool hasSelection;
  final String rejectLabel;
  final String approveLabel;
  final VoidCallback onReject;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.all(AppSpacing.md),
    child: Row(
      children: [
        Expanded(
          child: AppButton.destructiveOutline(
            label: rejectLabel,
            onPressed: busy || !hasSelection ? null : onReject,
            compact: true,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppButton.successOutline(
            label: approveLabel,
            onPressed: busy || !hasSelection ? null : onApprove,
            compact: true,
          ),
        ),
      ],
    ),
  );
}
