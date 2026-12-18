import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/components/inputs/app_field_error.dart';
import 'package:gasione_core_ui/src/design_system/components/typography/app_label.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_spacing.dart';

import '../dialogs/app_date_picker.dart';
import 'app_input_style.dart';

typedef AppDateFormatter = String Function(
  BuildContext context,
  DateTime value,
);

class AppDateFormField extends StatelessWidget {
  AppDateFormField({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.hint,
    this.helperText,
    this.helperMaxLines,
    this.tooltip,
    this.enabled = true,
    this.labelAbove = true,
    this.requiredIndicator = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.formatter,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    super.key,
  }) : assert(!lastDate.isBefore(firstDate));

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? hint;
  final String? helperText;
  final int? helperMaxLines;
  final String? tooltip;
  final bool enabled;
  final bool labelAbove;
  final bool requiredIndicator;
  final DateTime? currentDate;
  final SelectableDayPredicate? selectableDayPredicate;
  final AppDateFormatter? formatter;
  final FormFieldValidator<DateTime>? validator;
  final AutovalidateMode autovalidateMode;

  @override
  Widget build(BuildContext context) {
    final field = FormField<DateTime>(
      key: ValueKey(value),
      initialValue: value,
      enabled: enabled,
      validator: validator,
      autovalidateMode: autovalidateMode,
      builder: (fieldState) {
        final selectedDate = fieldState.value;
        final formattedValue = selectedDate == null
            ? null
            : (formatter?.call(context, selectedDate) ??
                  MaterialLocalizations.of(context)
                      .formatMediumDate(selectedDate));
        final canInteract = enabled && onChanged != null;

        return Semantics(
          button: true,
          enabled: canInteract,
          label: label,
          child: InkWell(
            onTap: canInteract ? () => _pickDate(context, fieldState) : null,
            child: InputDecorator(
              baseStyle: AppInputStyle.textStyle(context, enabled: canInteract),
              isEmpty: selectedDate == null,
              decoration: InputDecoration(
                enabled: canInteract,
                label: labelAbove
                    ? null
                    : AppLabel(
                        text: label,
                        requiredIndicator: requiredIndicator,
                        tooltip: tooltip,
                      ),
                hintText: hint,
                helperText: helperText,
                helperMaxLines: helperMaxLines,
                error: fieldState.errorText == null
                    ? null
                    : AppInputDecorationError(
                        fieldState.errorText!,
                        helperText: helperText,
                        helperMaxLines: helperMaxLines,
                      ),
                suffixIcon: const Icon(Icons.calendar_today_outlined),
              ).applyDefaults(AppInputStyle.decoration(context)),
              child: formattedValue == null
                  ? null
                  : Text(
                      formattedValue,
                      style: AppInputStyle.textStyle(
                        context,
                        enabled: canInteract,
                      ),
                    ),
            ),
          ),
        );
      },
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

  Future<void> _pickDate(
    BuildContext context,
    FormFieldState<DateTime> field,
  ) async {
    final selectedDate = await showAppDatePicker(
      context,
      title: label,
      initialDate: field.value,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      selectableDayPredicate: selectableDayPredicate,
    );
    if (selectedDate == null || !field.mounted) {
      return;
    }

    field.didChange(selectedDate);
    onChanged?.call(selectedDate);
  }
}
