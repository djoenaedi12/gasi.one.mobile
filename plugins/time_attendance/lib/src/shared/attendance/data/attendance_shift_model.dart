import '../domain/attendance_shift.dart';

abstract final class AttendanceShiftModel {
  static AttendanceShift? decode(
    Object? value, {
    required DateTime date,
    required String timezone,
  }) {
    if (value is! Map) return null;

    final name = _nonEmptyString(value['name']);
    final dayOff = value['day_off'] == true;
    final crossDay = value['cross_day'] == true;
    final scheduledIn = _scheduledTime(date, value['schedule_in'], timezone);
    final checkOutDate = crossDay
        ? DateTime(date.year, date.month, date.day + 1)
        : date;
    final scheduledOut = _scheduledTime(
      checkOutDate,
      value['schedule_out'],
      timezone,
    );

    if (name == null &&
        !dayOff &&
        scheduledIn == null &&
        scheduledOut == null) {
      return null;
    }

    final hasDispensation = value['dispensation'] == true;
    final checkInGrace = hasDispensation ? value['clock_in_dispensation'] : 0;
    final checkOutGrace = hasDispensation ? value['clock_out_dispensation'] : 0;
    final location = value['working_location'];
    return AttendanceShift(
      name: name,
      dayOff: dayOff,
      crossDay: crossDay,
      scheduledCheckIn: dayOff ? null : scheduledIn,
      scheduledCheckOut: dayOff ? null : scheduledOut,
      checkInDispensation: checkInGrace is num ? checkInGrace : null,
      checkOutDispensation: checkOutGrace is num ? checkOutGrace : null,
      workingLocation: location is Map
          ? _nonEmptyString(location['name'])
          : null,
    );
  }

  static DateTime? _scheduledTime(DateTime date, Object? value, String zone) {
    final time = _nonEmptyString(value);
    if (time == null) return null;
    final dateKey = date.toIso8601String().split('T').first;
    return DateTime.tryParse('$dateKey $time$zone')?.toLocal();
  }

  static String? _nonEmptyString(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;
}
