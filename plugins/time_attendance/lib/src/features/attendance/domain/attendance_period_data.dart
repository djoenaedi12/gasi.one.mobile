import '../../../shared/attendance/domain/attendance_record.dart';
import 'attendance_calendar.dart';
import 'attendance_period_summary.dart';

/// The full period data already loaded to calculate the summary.
final class AttendancePeriodData {
  AttendancePeriodData({
    required List<DateTime> dates,
    required this.calendar,
    required Map<DateTime, AttendanceRecord> records,
    required this.summary,
  }) : dates = List.unmodifiable(dates),
       records = Map.unmodifiable(records);

  final List<DateTime> dates;
  final AttendanceCalendar calendar;
  final Map<DateTime, AttendanceRecord> records;
  final AttendancePeriodSummary summary;

  AttendanceLogEntry entryFor(DateTime date) =>
      calendar.entryFor(date, records[date]);
}
