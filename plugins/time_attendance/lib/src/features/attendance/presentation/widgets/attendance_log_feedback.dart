import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/domain/attendance_record.dart';
import '../../../../shared/attendance/domain/attendance_shift.dart';
import '../../domain/attendance_calendar.dart';
import 'attendance_recent_log_card.dart';

AttendanceRecord attendanceSkeletonRecord(
  DateTime date,
  TimeAttendanceLocalizations strings,
) => AttendanceRecord(
  checkInTransaction: AttendanceTransaction(
    time: date,
    workingLocation: strings.workingLocation,
  ),
  checkOutTransaction: AttendanceTransaction(
    time: date,
    workingLocation: strings.workingLocation,
  ),
  shift: AttendanceShift(
    name: strings.shift,
    scheduledCheckIn: date,
    scheduledCheckOut: date,
    checkInDispensation: 0,
  ),
);

class AttendanceLogSkeleton extends StatelessWidget {
  const AttendanceLogSkeleton({
    super.key,
    required this.title,
    required this.today,
    required this.dates,
    this.onViewAll,
  });

  final String title;
  final DateTime today;
  final List<DateTime> dates;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return AppSkeleton(
      child: AttendanceRecentLogCard(
        title: title,
        today: today,
        dates: dates,
        records: {
          for (final date in dates)
            date: AttendanceLogEntry(
              record: attendanceSkeletonRecord(date, strings),
            ),
        },
        onViewAll: onViewAll,
      ),
    );
  }
}

class AttendanceLogErrorCard extends StatelessWidget {
  const AttendanceLogErrorCard({
    super.key,
    required this.title,
    required this.failure,
    required this.onRetry,
  });

  final String title;
  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppText(title, variant: AppTextVariant.title),
        AppErrorView(
          message: failure.localizedMessage(AppLocalizations.of(context)),
          actionLabel: AppLocalizations.of(context).retry,
          onAction: onRetry,
        ),
      ],
    ),
  );
}
