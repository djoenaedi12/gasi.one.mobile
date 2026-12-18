import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/components/inputs/app_choice_option.dart';
import 'package:gasione_core_ui/src/design_system/components/inputs/app_field_error.dart';
import 'package:gasione_core_ui/src/design_system/components/typography/app_label.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_spacing.dart';

import 'app_input_style.dart';

class AppSelectFormField<T> extends StatelessWidget {
  const AppSelectFormField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
    this.helperText,
    this.helperMaxLines,
    this.tooltip,
    this.enabled = true,
    this.searchable = false,
    this.labelAbove = true,
    this.requiredIndicator = false,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    super.key,
  });

  final String label;
  final T? value;
  final List<AppChoiceOption<T>> options;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  final String? helperText;
  final int? helperMaxLines;
  final String? tooltip;
  final bool enabled;
  final bool searchable;
  final bool labelAbove;
  final bool requiredIndicator;
  final FormFieldValidator<T>? validator;
  final AutovalidateMode autovalidateMode;

  @override
  Widget build(BuildContext context) {
    final field = DropdownMenuFormField<T>(
      initialSelection: value,
      inputDecorationTheme: AppInputStyle.decoration(context)
          .copyWith(helperMaxLines: helperMaxLines),
      textStyle: AppInputStyle.textStyle(
        context,
        enabled: enabled && onChanged != null,
      ),
      enabled: enabled && onChanged != null,
      expandedInsets: EdgeInsets.zero,
      selectOnly: !searchable,
      enableFilter: searchable,
      enableSearch: searchable,
      label: labelAbove
          ? null
          : AppLabel(
              text: label,
              requiredIndicator: requiredIndicator,
              tooltip: tooltip,
            ),
      hintText: hint,
      helperText: helperText,
      validator: validator,
      errorBuilder: (_, errorText) => AppInputDecorationError(
        errorText,
        helperText: helperText,
        helperMaxLines: helperMaxLines,
      ),
      autovalidateMode: autovalidateMode,
      onSelected: onChanged,
      dropdownMenuEntries: [
        for (final option in options)
          DropdownMenuEntry<T>(
            value: option.value,
            label: option.label,
            enabled: option.enabled,
            leadingIcon: option.icon == null ? null : Icon(option.icon),
          ),
      ],
    );

    if (!labelAbove) {
      return field;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppLabel(
          text: label,
          requiredIndicator: requiredIndicator,
          tooltip: tooltip,
        ),
        const SizedBox(height: AppSpacing.xs),
        field,
      ],
    );
  }
}
