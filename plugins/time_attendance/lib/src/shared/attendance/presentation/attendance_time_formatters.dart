import 'package:intl/intl.dart';

import '../../../localization/l10n/time_attendance_localizations.dart';
import '../domain/attendance_shift.dart';

String formatAttendanceTime(
  DateTime? value,
  DateTime? attendanceDate,
  TimeAttendanceLocalizations strings, {
  bool includeDate = false,
}) {
  if (value == null) return '—';
  final label = DateFormat(
    includeDate ? 'd MMM y · HH:mm' : 'HH:mm',
    strings.localeName,
  ).format(value);
  if (attendanceDate == null) return label;

  final day = DateTime.utc(value.year, value.month, value.day);
  final attendanceDay = DateTime.utc(
    attendanceDate.year,
    attendanceDate.month,
    attendanceDate.day,
  );
  final difference = day.difference(attendanceDay).inDays;
  if (difference == 0) return label;
  final sign = difference > 0 ? '+' : '';
  final unit = difference.abs() == 1 ? strings.day : strings.days;
  return '$label ($sign$difference $unit)';
}

/// Formats the scheduled shift, retaining the overnight marker from the API.
String? formatAttendanceShiftHours(
  AttendanceShift? shift,
  DateTime attendanceDate,
  TimeAttendanceLocalizations strings,
) {
  final checkIn = shift?.scheduledCheckIn;
  final checkOut = shift?.scheduledCheckOut;
  if (checkIn == null && checkOut == null) return null;

  final from = formatAttendanceTime(checkIn, attendanceDate, strings);
  final to = shift?.crossDay == true && checkOut != null
      ? '${DateFormat('HH:mm', strings.localeName).format(checkOut)} (+1 ${strings.day})'
      : formatAttendanceTime(checkOut, attendanceDate, strings);
  return '$from – $to';
}

String? formatAttendanceShiftInfo(
  AttendanceShift? shift,
  DateTime attendanceDate,
  TimeAttendanceLocalizations strings,
) {
  final name =
      shift?.name ?? (shift?.dayOff == true ? strings.attendanceDayOff : null);
  final hours = formatAttendanceShiftHours(shift, attendanceDate, strings);
  final parts = [?name, ?hours];
  return parts.isEmpty ? null : parts.join(' · ');
}
