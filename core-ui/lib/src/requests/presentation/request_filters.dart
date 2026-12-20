import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/dialogs/app_choice_dialog.dart';
import '../../design_system/components/inputs/app_choice_option.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../pickers/reference/reference_picker.dart';

/// A feature-owned filter change that can be safely merged with other active
/// request filters.
final class RequestFilterUpdate {
  const RequestFilterUpdate({
    this.values = const {},
    this.removedKeys = const {},
  });

  final Map<String, Object?> values;
  final Set<String> removedKeys;

  Map<String, Object?> applyTo(Map<String, Object?> current) =>
      Map<String, Object?>.from(current)
        ..removeWhere((key, _) => removedKeys.contains(key))
        ..addAll(values);
}

/// Describes one filter chip without exposing feature query names to core UI.
final class RequestFilterDefinition {
  const RequestFilterDefinition({
    required this.label,
    required this.active,
    required this.open,
    this.clear,
  });

  factory RequestFilterDefinition.choice({
    required String title,
    required String label,
    required String selectionKey,
    required Set<String> selected,
    required List<AppChoiceOption<String>> options,
    bool singleSelection = false,
  }) {
    final clear = RequestFilterUpdate(removedKeys: {selectionKey});
    return RequestFilterDefinition(
      label: label,
      active: selected.isNotEmpty,
      clear: clear,
      open: (context) async {
        final result = await showAppChoiceDialog(
          context,
          title: title,
          options: options,
          selected: selected,
          singleSelection: singleSelection,
        );
        if (result == null) return null;
        if (result.isEmpty) return clear;
        return RequestFilterUpdate(values: {selectionKey: result.toList()});
      },
    );
  }

  factory RequestFilterDefinition.multiSelectReference({
    required String title,
    required RequestReferenceRepository references,
    required RequestReferenceKind kind,
    required List<RequestReference> selected,
    required String selectionKey,
    Set<String> removedKeys = const {},
    Map<String, Object?> filters = const {},
  }) {
    final keys = {selectionKey, ...removedKeys};
    final clear = RequestFilterUpdate(removedKeys: keys);
    return RequestFilterDefinition(
      label: switch (selected) {
        [] => title,
        [final item] => item.label.isEmpty ? title : item.label,
        _ => '$title · ${selected.length}',
      },
      active: selected.isNotEmpty,
      clear: clear,
      open: (context) async {
        final selection = await ReferencePicker.showMultiSelectDialog(
          context,
          title: title,
          repository: references,
          kind: kind,
          initialSelection: selected,
          filters: filters,
        );
        if (selection == null) return null;
        if (selection.isEmpty) return clear;
        return RequestFilterUpdate(
          removedKeys: keys,
          values: {selectionKey: selection},
        );
      },
    );
  }

  final String label;
  final bool active;
  final Future<RequestFilterUpdate?> Function(BuildContext context) open;
  final RequestFilterUpdate? clear;
}

/// Secondary filters opened from the toolbar button. Quick filters such as
/// status and period remain visible as separate chips.
final class RequestMoreFilterDefinition {
  const RequestMoreFilterDefinition({
    required this.active,
    required this.open,
    this.clear,
  });

  final bool active;
  final Future<RequestFilterUpdate?> Function(BuildContext context) open;
  final RequestFilterUpdate? clear;
}

class RequestFilterChip extends StatelessWidget {
  const RequestFilterChip({
    super.key,
    required this.label,
    required this.active,
    required this.onPressed,
    this.onClear,
  });

  final String label;
  final bool active;
  final VoidCallback? onPressed;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: active ? colors.accent : colors.card,
      shape: StadiumBorder(
        side: BorderSide(color: active ? colors.primary : colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: active && onClear != null
                ? AppSpacing.controlInset
                : AppSpacing.sm,
            top: AppSpacing.xs,
            bottom: AppSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: active ? colors.primary : colors.mutedForeground,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              if (active && onClear != null)
                InkWell(
                  onTap: onClear,
                  customBorder: const CircleBorder(),
                  child: Icon(Icons.cancel, size: 20, color: colors.primary),
                )
              else
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 20,
                  color: colors.mutedForeground,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
