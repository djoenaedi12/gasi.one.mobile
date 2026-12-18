import 'package:flutter/material.dart';

import 'app_date_picker.dart';

/// Opens the app's time picker in dial mode with manual entry available.
Future<TimeOfDay?> showAppTimePicker(
  BuildContext context, {
  TimeOfDay? initialTime,
  String? title,
  bool? alwaysUse24HourFormat,
}) => showTimePicker(
  context: context,
  helpText: title,
  initialTime: initialTime ?? TimeOfDay.now(),
  initialEntryMode: TimePickerEntryMode.dial,
  builder: alwaysUse24HourFormat == null
      ? null
      : (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(alwaysUse24HourFormat: alwaysUse24HourFormat),
          child: child!,
        ),
);

/// Selects a date and time, returning a value after both dialogs are confirmed.
Future<DateTime?> showAppDateTimePicker(
  BuildContext context, {
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? initialDate,
  String? title,
  bool? alwaysUse24HourFormat,
}) async {
  final date = await showAppDatePicker(
    context,
    title: title,
    firstDate: firstDate,
    lastDate: lastDate,
    initialDate: initialDate,
  );
  if (date == null || !context.mounted) return null;

  final time = await showAppTimePicker(
    context,
    title: title,
    initialTime: initialDate == null
        ? null
        : TimeOfDay.fromDateTime(initialDate),
    alwaysUse24HourFormat: alwaysUse24HourFormat,
  );
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
