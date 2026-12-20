import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_spacing.dart';
import '../../foundations/app_typography.dart';
import '../buttons/app_icon_button.dart';
import '../typography/app_text.dart';

final class AppCalendarMarker {
  const AppCalendarMarker({required this.label, required this.color});

  final String label;
  final Color color;
}

/// A month calendar for viewing dated information and selecting a day.
class AppCalendar extends StatefulWidget {
  const AppCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.selectedDate,
    required this.onDateSelected,
    this.markersForDate,
    this.showMonthHeader = true,
  });

  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? selectedDate;
  final ValueChanged<DateTime>? onDateSelected;
  final List<AppCalendarMarker> Function(DateTime)? markersForDate;
  final bool showMonthHeader;

  @override
  State<AppCalendar> createState() => _AppCalendarState();
}

class _AppCalendarState extends State<AppCalendar> {
  late DateTime _focusedDate;

  @override
  void initState() {
    super.initState();
    _focusedDate = _clamp(widget.selectedDate ?? DateTime.now());
  }

  @override
  void didUpdateWidget(AppCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate != oldWidget.selectedDate ||
        widget.firstDate != oldWidget.firstDate ||
        widget.lastDate != oldWidget.lastDate) {
      _focusedDate = _clamp(widget.selectedDate ?? _focusedDate);
    }
  }

  DateTime _clamp(DateTime date) {
    final day = DateUtils.dateOnly(date);
    final first = DateUtils.dateOnly(widget.firstDate);
    final last = DateUtils.dateOnly(widget.lastDate);
    if (day.isBefore(first)) return first;
    if (day.isAfter(last)) return last;
    return day;
  }

  void _moveMonth(int offset) {
    setState(() {
      _focusedDate = _clamp(
        DateTime(_focusedDate.year, _focusedDate.month + offset),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final locale = Localizations.localeOf(context).toString();
    final localizations = MaterialLocalizations.of(context);
    final firstWeekdayIndex = (localizations.firstDayOfWeekIndex + 6) % 7;
    final month = DateTime(_focusedDate.year, _focusedDate.month);
    final firstMonth = DateTime(widget.firstDate.year, widget.firstDate.month);
    final lastMonth = DateTime(widget.lastDate.year, widget.lastDate.month);
    final dayStyle = typography.bodyMedium!.copyWith(color: colors.foreground);
    final weekdayStyle = typography.bodySmall!.copyWith(
      color: colors.mutedForeground,
    );
    return Column(
      children: [
        if (widget.showMonthHeader)
          Row(
            children: [
              AppIconButton.ghost(
                icon: Icons.chevron_left,
                tooltip: localizations.previousMonthTooltip,
                size: 36,
                onPressed: month.isAfter(firstMonth)
                    ? () => _moveMonth(-1)
                    : null,
              ),
              Expanded(
                child: AppText(
                  DateFormat.yMMMM(locale).format(month),
                  variant: AppTextVariant.title,
                  textAlign: TextAlign.center,
                ),
              ),
              AppIconButton.ghost(
                icon: Icons.chevron_right,
                tooltip: localizations.nextMonthTooltip,
                size: 36,
                onPressed: month.isBefore(lastMonth)
                    ? () => _moveMonth(1)
                    : null,
              ),
            ],
          ),
        TableCalendar<AppCalendarMarker>(
          firstDay: widget.firstDate,
          lastDay: widget.lastDate,
          focusedDay: _focusedDate,
          locale: locale,
          headerVisible: false,
          rowHeight: 48,
          daysOfWeekHeight: 24,
          availableCalendarFormats: const {CalendarFormat.month: 'Month'},
          availableGestures: AvailableGestures.horizontalSwipe,
          rangeSelectionMode: RangeSelectionMode.disabled,
          startingDayOfWeek: StartingDayOfWeek.values[firstWeekdayIndex],
          selectedDayPredicate: (date) =>
              DateUtils.isSameDay(date, widget.selectedDate),
          onDaySelected: widget.onDateSelected == null
              ? null
              : (selected, focused) {
                  setState(() => _focusedDate = _clamp(focused));
                  widget.onDateSelected!(DateUtils.dateOnly(selected));
                },
          onPageChanged: (focused) =>
              setState(() => _focusedDate = _clamp(focused)),
          eventLoader: (date) =>
              widget.markersForDate?.call(DateUtils.dateOnly(date)) ?? const [],
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: weekdayStyle,
            weekendStyle: weekdayStyle,
          ),
          calendarStyle: CalendarStyle(
            outsideDaysVisible: false,
            canMarkersOverflow: false,
            // Reserve a separate bottom lane for status markers.
            cellMargin: const EdgeInsets.fromLTRB(
              AppSpacing.xxs,
              AppSpacing.xxs,
              AppSpacing.xxs,
              AppSpacing.sm,
            ),
            markersAutoAligned: false,
            markersOffset: const PositionedOffset(bottom: AppSpacing.xxs),
            defaultTextStyle: dayStyle,
            weekendTextStyle: dayStyle,
            disabledTextStyle: dayStyle.copyWith(
              color: colors.mutedForeground.withValues(alpha: 0.45),
            ),
            selectedTextStyle: dayStyle.copyWith(
              color: colors.accentForeground,
              fontWeight: FontWeight.w600,
            ),
            selectedDecoration: BoxDecoration(
              color: colors.accent,
              border: Border.all(color: colors.primary),
              shape: BoxShape.circle,
            ),
            todayTextStyle: dayStyle.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
            todayDecoration: BoxDecoration(
              border: Border.all(color: colors.primary),
              shape: BoxShape.circle,
            ),
            markerSize: 6,
            markersMaxCount: 3,
          ),
          calendarBuilders: CalendarBuilders<AppCalendarMarker>(
            singleMarkerBuilder: (context, date, marker) => Semantics(
              label: marker.label,
              child: Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  color: marker.color,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
