import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/domain/attendance_record.dart';
import '../../domain/attendance_calendar.dart';

/// One status badge for the recent log and its daily detail dialog.
class AttendanceLogStatusBadge extends StatelessWidget {
  const AttendanceLogStatusBadge({
    super.key,
    required this.date,
    required this.today,
    required this.record,
    this.holiday,
  });

  final DateTime date;
  final DateTime today;
  final AttendanceRecord record;
  final AttendanceHoliday? holiday;

  @override
  Widget build(BuildContext context) {
    final status = attendanceLogStatus(
      context,
      date: date,
      today: today,
      record: record,
      holiday: holiday,
    );
    return AppBadge(
      label: status.label,
      backgroundColor: status.background,
      foregroundColor: status.foreground,
    );
  }
}

({String label, Color background, Color foreground}) attendanceLogStatus(
  BuildContext context, {
  required DateTime date,
  required DateTime today,
  required AttendanceRecord record,
  AttendanceHoliday? holiday,
}) {
  final strings = TimeAttendanceLocalizations.of(context);
  final colors = context.appColors;
  final inProgress =
      record.scheduledCheckOut?.isAfter(DateTime.now()) ?? date == today;
  final (label, background, foreground) = switch (record.status) {
    _ when holiday?.isObserved == true => (
      attendanceHolidayLabel(holiday!, strings),
      colors.muted,
      colors.mutedForeground,
    ),
    _ when record.shift?.dayOff == true => (
      strings.attendanceDayOff,
      colors.muted,
      colors.mutedForeground,
    ),
    AttendanceRecordStatus.notCheckedIn => (
      strings.attendanceNoRecord,
      colors.muted,
      colors.mutedForeground,
    ),
    AttendanceRecordStatus.checkedIn when inProgress => (
      strings.attendanceInProgress,
      colors.infoSoft,
      colors.infoText,
    ),
    AttendanceRecordStatus.checkedIn => (
      strings.attendanceMissedCheckOut,
      colors.destructiveSoft,
      colors.destructiveText,
    ),
    AttendanceRecordStatus.checkedOut when record.checkIn == null => (
      strings.attendanceMissedCheckIn,
      colors.destructiveSoft,
      colors.destructiveText,
    ),
    AttendanceRecordStatus.checkedOut when record.late == true => (
      strings.attendanceLate,
      colors.warningSoft,
      colors.warningText,
    ),
    AttendanceRecordStatus.checkedOut when record.late == false => (
      strings.attendanceOnTime,
      colors.successSoft,
      colors.successText,
    ),
    AttendanceRecordStatus.checkedOut => (
      strings.attendanceRecorded,
      colors.muted,
      colors.mutedForeground,
    ),
  };
  return (label: label, background: background, foreground: foreground);
}

String attendanceHolidayLabel(
  AttendanceHoliday holiday,
  TimeAttendanceLocalizations strings,
) => holiday.isCollectiveLeave
    ? strings.attendanceCollectiveLeave
    : strings.attendancePublicHoliday;
