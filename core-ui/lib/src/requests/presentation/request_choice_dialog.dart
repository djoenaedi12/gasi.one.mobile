import 'package:flutter/material.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/dialogs/app_dialog.dart';
import '../../design_system/components/inputs/app_checkbox_form_field.dart';
import '../../design_system/components/inputs/app_choice_option.dart';
import '../../design_system/components/inputs/app_radio_group.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../localization/request_localizations.dart';

/// Allows a single immediate choice or multiple choices with Clear and Apply.
Future<Set<T>?> showRequestChoiceDialog<T extends Object>(
  BuildContext context, {
  required String title,
  required List<AppChoiceOption<T>> options,
  required Set<T> selected,
  bool singleSelection = false,
  bool barrierDismissible = false,
}) => showDialog<Set<T>>(
  context: context,
  barrierDismissible: barrierDismissible,
  builder: (_) => _RequestChoiceDialog<T>(
    title: title,
    options: options,
    selected: selected,
    singleSelection: singleSelection,
  ),
);

class _RequestChoiceDialog<T extends Object> extends StatefulWidget {
  const _RequestChoiceDialog({
    required this.title,
    required this.options,
    required this.selected,
    required this.singleSelection,
  });

  final String title;
  final List<AppChoiceOption<T>> options;
  final Set<T> selected;
  final bool singleSelection;

  @override
  State<_RequestChoiceDialog<T>> createState() =>
      _RequestChoiceDialogState<T>();
}

class _RequestChoiceDialogState<T extends Object>
    extends State<_RequestChoiceDialog<T>> {
  late Set<T> _selected;

  @override
  void initState() {
    super.initState();
    _selected = {...widget.selected};
  }

  void _toggle(T value, bool selected) {
    setState(() {
      if (selected) {
        _selected.add(value);
      } else {
        _selected.remove(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      header: AppDialogHeader(title: widget.title),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: widget.singleSelection
            ? AppRadioGroup<T>(
                label: widget.title,
                labelVisible: false,
                compact: true,
                value: _selected.isEmpty ? null : _selected.first,
                options: widget.options,
                onChanged: (value) => Navigator.pop(context, <T>{?value}),
                onReselected: (_) => Navigator.pop(context),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in widget.options)
                    AppCheckboxFormField(
                      label: option.label,
                      compact: true,
                      enabled: option.enabled,
                      value: _selected.contains(option.value),
                      onChanged: (value) => _toggle(option.value, value),
                    ),
                ],
              ),
      ),
      footer: widget.singleSelection
          ? null
          : _ChoiceDialogFooter(
              selectedCount: _selected.length,
              onClear: () => Navigator.pop(context, <T>{}),
              onApply: () =>
                  Navigator.pop(context, Set<T>.unmodifiable(_selected)),
            ),
    );
  }
}

class _ChoiceDialogFooter extends StatelessWidget {
  const _ChoiceDialogFooter({
    required this.selectedCount,
    required this.onClear,
    required this.onApply,
  });

  final int selectedCount;
  final VoidCallback onClear;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: AppButton.outline(label: strings.clear, onPressed: onClear),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppButton.primary(
              label: strings.applySelection(selectedCount),
              onPressed: onApply,
            ),
          ),
        ],
      ),
    );
  }
}
