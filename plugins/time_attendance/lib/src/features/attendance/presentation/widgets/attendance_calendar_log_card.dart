import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../domain/attendance_calendar.dart';
import '../../domain/attendance_period_data.dart';
import '../attendance_summary_period.dart';
import 'attendance_daily_card.dart';
import 'attendance_log_feedback.dart';
import 'attendance_log_status_badge.dart';

class AttendanceCalendarLogCard extends StatelessWidget {
  const AttendanceCalendarLogCard({
    super.key,
    required this.today,
    required this.period,
    required this.data,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onRecordTap,
  });

  final DateTime today;
  final AttendanceSummaryPeriod period;
  final AttendancePeriodData? data;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final void Function(DateTime, AttendanceLogEntry) onRecordTap;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final dates = period.recentDates(today);
    if (dates.isEmpty) {
      return AppCard(child: AppText(strings.attendanceNoRecord));
    }
    final first = period.range.start;
    final last = dates.first;
    final selected = selectedDate;
    final date =
        selected != null && !selected.isBefore(first) && !selected.isAfter(last)
        ? selected
        : last;
    final entry =
        data?.entryFor(date) ??
        AttendanceLogEntry(record: attendanceSkeletonRecord(date, strings));
    final loading = data == null;
    return AppSkeleton(
      enabled: loading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          AppCard(
            child: AppCalendar(
              firstDate: first,
              lastDate: last,
              selectedDate: date,
              showMonthHeader:
                  first.year != last.year || first.month != last.month,
              onDateSelected: loading ? null : onDateSelected,
              markersForDate: (day) {
                final item = data?.entryFor(day);
                if (item == null) return const [];
                final status = attendanceLogStatus(
                  context,
                  date: day,
                  today: today,
                  record: item.record,
                  holiday: item.holiday,
                );
                return [
                  AppCalendarMarker(
                    label: status.label,
                    color: status.foreground,
                  ),
                ];
              },
            ),
          ),
          AttendanceDailyCard(
            title: strings.attendanceDetails,
            date: date,
            record: entry.record,
            holiday: entry.holiday,
            statusBadge: AttendanceLogStatusBadge(
              date: date,
              today: today,
              record: entry.record,
              holiday: entry.holiday,
            ),
            onTap: loading ? null : () => onRecordTap(date, entry),
          ),
        ],
      ),
    );
  }
}
