/// Named routes owned by the Time & Attendance plugin.
abstract final class TimeAttendanceRoutes {
  static const overview = '/time-attendance';
  static const attendance = '/time-attendance/attendance';
  static const workFromHome = '/time-attendance/work-from-home';
  static const flexHour = '/time-attendance/flex-hour';
  static const correction = '/time-attendance/correction';
  static const correctionForm = '/time-attendance/correction/form';
  static const overtime = '/time-attendance/overtime';
  static const leave = '/time-attendance/leave';

  static String correctionFormFor(DateTime date) => Uri(
    path: correctionForm,
    queryParameters: {'date': date.toIso8601String().split('T').first},
  ).toString();
}
