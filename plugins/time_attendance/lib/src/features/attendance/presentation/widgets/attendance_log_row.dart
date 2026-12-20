import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:intl/intl.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/presentation/attendance_time_formatters.dart';
import '../../domain/attendance_calendar.dart';
import 'attendance_log_status_badge.dart';

class AttendanceLogRow extends StatelessWidget {
  const AttendanceLogRow({
    super.key,
    required this.date,
    required this.today,
    required this.entry,
    this.onTap,
  });

  final DateTime date;
  final DateTime today;
  final AttendanceLogEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final record = entry.record;
    final holiday = entry.holiday;
    final shiftInfo = holiday?.isObserved == true
        ? null
        : formatAttendanceShiftInfo(record.shift, date, strings) ??
              strings.attendanceNoShift;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xxs,
          children: [
            Row(
              spacing: AppSpacing.xs,
              children: [
                Expanded(
                  child: AppText(
                    DateFormat('EEE, d MMM y', strings.localeName).format(date),
                    variant: AppTextVariant.title,
                  ),
                ),
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: AttendanceLogStatusBadge(
                      date: date,
                      today: today,
                      record: record,
                      holiday: holiday,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: context.appColors.mutedForeground,
                ),
              ],
            ),
            if (shiftInfo != null && shiftInfo != strings.attendanceDayOff)
              AppText(
                shiftInfo,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            if (holiday != null &&
                (holiday.description != null || !holiday.isObserved))
              AppText(
                holiday.description ?? attendanceHolidayLabel(holiday, strings),
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            if (!entry.isNonWorkingDay ||
                record.checkIn != null ||
                record.checkOut != null)
              AppText(
                strings.attendanceInOut(
                  formatAttendanceTime(record.checkIn, date, strings),
                  formatAttendanceTime(record.checkOut, date, strings),
                ),
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
          ],
        ),
      ),
    );
  }
}
