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
