import 'package:calendar_date_picker2/calendar_date_picker2.dart'
    show
        CalendarDatePicker2,
        CalendarDatePicker2Config,
        CalendarDatePicker2Type;
import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_spacing.dart';
import '../buttons/app_button.dart';
import 'app_dialog.dart';

Future<DateTime?> showAppDatePicker(
  BuildContext context, {
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? initialDate,
  DateTime? currentDate,
  SelectableDayPredicate? selectableDayPredicate,
  String? title,
}) async {
  final selection = await _showCalendar(
    context,
    type: CalendarDatePicker2Type.single,
    title: title ?? MaterialLocalizations.of(context).datePickerHelpText,
    firstDate: firstDate,
    lastDate: lastDate,
    initialDates: [initialDate ?? currentDate ?? DateTime.now()],
    minimumSelection: 1,
    currentDate: currentDate,
    selectableDayPredicate: selectableDayPredicate,
  );
  return selection?.single;
}

Future<DateTimeRange?> showAppDateRangePicker(
  BuildContext context, {
  required DateTime firstDate,
  required DateTime lastDate,
  DateTimeRange? initialDateRange,
  bool allowSingleDay = false,
}) async {
  final selection = await _showCalendar(
    context,
    type: CalendarDatePicker2Type.range,
    title: MaterialLocalizations.of(context).dateRangePickerHelpText,
    firstDate: firstDate,
    lastDate: lastDate,
    minimumSelection: allowSingleDay ? 1 : 2,
    initialDates: [
      if (initialDateRange != null) ...[
        initialDateRange.start,
        initialDateRange.end,
      ],
    ],
  );
  if (selection == null) return null;
  return DateTimeRange(start: selection.first, end: selection.last);
}

Future<List<DateTime>?> _showCalendar(
  BuildContext context, {
  required CalendarDatePicker2Type type,
  required String title,
  required DateTime firstDate,
  required DateTime lastDate,
  required List<DateTime> initialDates,
  required int minimumSelection,
  DateTime? currentDate,
  SelectableDayPredicate? selectableDayPredicate,
}) {
  final first = DateUtils.dateOnly(firstDate);
  final last = DateUtils.dateOnly(lastDate);
  assert(!last.isBefore(first));
  final initial = initialDates.map(DateUtils.dateOnly).toList();
  var displayedDate = initial.firstOrNull ?? DateUtils.dateOnly(DateTime.now());
  if (displayedDate.isBefore(first)) displayedDate = first;
  if (displayedDate.isAfter(last)) displayedDate = last;

  final isRange = type == CalendarDatePicker2Type.range;
  final initialRange =
      initial.every((day) => !day.isBefore(first) && !day.isAfter(last))
      ? initial
      : <DateTime>[];
  var selection = isRange
      ? initialRange
      : [
          if (selectableDayPredicate?.call(displayedDate) ?? true)
            displayedDate,
        ];

  return showDialog<List<DateTime>>(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setState) {
        final strings = MaterialLocalizations.of(context);
        final colors = context.appColors;
        final canConfirm = selection.length >= minimumSelection;
        return AppDialog(
          maxWidth: 380,
          header: AppDialogHeader(title: title),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: CalendarDatePicker2(
              config: CalendarDatePicker2Config(
                calendarType: type,
                firstDate: first,
                lastDate: last,
                currentDate: currentDate,
                selectableDayPredicate: selectableDayPredicate,
                disableMonthPicker: true,
                selectedDayHighlightColor: colors.primary,
                selectedDayTextStyle: TextStyle(
                  color: colors.primaryForeground,
                ),
                selectedRangeHighlightColor: colors.accent,
                selectedRangeDayTextStyle: TextStyle(
                  color: colors.accentForeground,
                ),
              ),
              value: selection,
              displayedMonthDate: displayedDate,
              onDisplayedMonthChanged: (date) => displayedDate = date,
              onValueChanged: (dates) => setState(() => selection = dates),
            ),
          ),
          footer: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: AppSpacing.xs,
              overflowSpacing: AppSpacing.xs,
              children: [
                AppButton.ghost(
                  label: strings.cancelButtonLabel,
                  onPressed: () => Navigator.pop(context),
                ),
                AppButton.primary(
                  label: strings.okButtonLabel,
                  onPressed: canConfirm
                      ? () => Navigator.pop(context, selection)
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
