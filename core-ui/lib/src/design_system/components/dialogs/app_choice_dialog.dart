import 'package:flutter/material.dart';

import '../../../localization/l10n/app_localizations.dart';
import '../../foundations/app_spacing.dart';
import '../buttons/app_button.dart';
import '../inputs/app_checkbox_form_field.dart';
import '../inputs/app_choice_option.dart';
import '../inputs/app_radio_group.dart';
import 'app_dialog.dart';

/// Allows a single immediate choice or multiple choices with Clear and Apply.
Future<Set<T>?> showAppChoiceDialog<T extends Object>(
  BuildContext context, {
  required String title,
  required List<AppChoiceOption<T>> options,
  required Set<T> selected,
  bool singleSelection = false,
  bool barrierDismissible = false,
}) => showDialog<Set<T>>(
  context: context,
  barrierDismissible: barrierDismissible,
  builder: (_) => _AppChoiceDialog<T>(
    title: title,
    options: options,
    selected: selected,
    singleSelection: singleSelection,
  ),
);

class _AppChoiceDialog<T extends Object> extends StatefulWidget {
  const _AppChoiceDialog({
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
  State<_AppChoiceDialog<T>> createState() => _AppChoiceDialogState<T>();
}

class _AppChoiceDialogState<T extends Object>
    extends State<_AppChoiceDialog<T>> {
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
    final strings = AppLocalizations.of(context);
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
