import '../../../shared/attendance/domain/attendance_record.dart';
import 'attendance_calendar.dart';

final class AttendancePeriodSummary {
  const AttendancePeriodSummary({
    required this.elapsedWorkingDays,
    required this.totalWorkingDays,
    required this.present,
    required this.lateOrEarlyOut,
    required this.incomplete,
    required this.noRecord,
  });

  final int elapsedWorkingDays;
  final int totalWorkingDays;
  final int present;
  final int lateOrEarlyOut;
  final int incomplete;
  final int noRecord;

  factory AttendancePeriodSummary.calculate({
    required AttendanceCalendar calendar,
    required Map<DateTime, AttendanceRecord> records,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final workingSchedule = calendar.workingSchedule;
    var elapsedWorkingDays = 0;
    var present = 0;
    var lateOrEarlyOut = 0;
    var incomplete = 0;
    var noRecord = 0;

    for (final entry in workingSchedule.entries) {
      final date = entry.key;
      if (date.isAfter(today)) continue;
      elapsedWorkingDays++;
      final record = calendar.entryFor(date, records[date]).record;
      final effectiveShift = entry.value;
      if (effectiveShift.isLate(record.checkIn) == true ||
          effectiveShift.isEarlyOut(record.checkOut) == true) {
        lateOrEarlyOut++;
      }

      // A shift can finish on the following calendar day.
      final scheduledCheckOut = effectiveShift.scheduledCheckOut;
      final ended = scheduledCheckOut != null
          ? !scheduledCheckOut.isAfter(now)
          : date.isBefore(today);
      if (record.checkIn == null && record.checkOut == null) {
        if (ended) noRecord++;
      } else {
        present++;
        if (record.checkIn == null || (record.checkOut == null && ended)) {
          incomplete++;
        }
      }
    }

    return AttendancePeriodSummary(
      elapsedWorkingDays: elapsedWorkingDays,
      totalWorkingDays: workingSchedule.length,
      present: present,
      lateOrEarlyOut: lateOrEarlyOut,
      incomplete: incomplete,
      noRecord: noRecord,
    );
  }
}
