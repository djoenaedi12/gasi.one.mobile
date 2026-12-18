import 'package:intl/intl.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../domain/entities/attendance_correction_type.dart';

String formatCorrectionType(
  AttendanceCorrectionType type,
  TimeAttendanceLocalizations strings,
) => switch (type) {
  AttendanceCorrectionType.checkIn => strings.checkIn,
  AttendanceCorrectionType.checkOut => strings.checkOut,
  AttendanceCorrectionType.both => strings.checkInAndCheckOut,
};

String formatCorrectionTime(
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
