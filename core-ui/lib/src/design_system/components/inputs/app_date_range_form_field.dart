import 'package:flutter/material.dart';

import '../dialogs/app_date_picker.dart';
import 'app_picker_form_field.dart';

/// A date range form field using the shared calendar dialog.
class AppDateRangeFormField extends StatelessWidget {
  const AppDateRangeFormField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.hint,
    this.allowSingleDay = false,
    this.enabled = true,
    this.requiredIndicator = false,
    this.formatter,
    this.validator,
  });

  final String label;
  final DateTimeRange? value;
  final ValueChanged<DateTimeRange>? onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? hint;
  final bool allowSingleDay;
  final bool enabled;
  final bool requiredIndicator;
  final String Function(BuildContext, DateTimeRange)? formatter;
  final FormFieldValidator<DateTimeRange>? validator;

  @override
  Widget build(BuildContext context) => AppPickerFormField<DateTimeRange>(
    label: label,
    hint: hint,
    icon: Icons.calendar_today_outlined,
    value: value,
    labelOf: (range) {
      if (formatter case final format?) return format(context, range);
      final format = MaterialLocalizations.of(context).formatMediumDate;
      return DateUtils.isSameDay(range.start, range.end)
          ? format(range.start)
          : '${format(range.start)} – ${format(range.end)}';
    },
    requiredIndicator: requiredIndicator,
    enabled: enabled,
    validator: validator,
    onPick: (context) => showAppDateRangePicker(
      context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: value,
      allowSingleDay: allowSingleDay,
    ),
    onChanged: onChanged == null
        ? null
        : (range) {
            if (range != null) onChanged?.call(range);
          },
  );
}
