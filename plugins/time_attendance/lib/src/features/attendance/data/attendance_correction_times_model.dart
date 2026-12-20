import '../domain/attendance_calendar.dart';

/// Combines approved corrections in request order, retaining each corrected punch.
abstract final class AttendanceCorrectionTimesModel {
  static AttendanceCorrectionTimes merge(
    Map<String, dynamic> row,
    String zone,
    AttendanceCorrectionTimes? previous,
  ) {
    final type = row['correction_type'];
    return AttendanceCorrectionTimes(
      checkIn: type != 'CHECK_OUT' && row['check_in'] != null
          ? _time(row['check_in'], zone)
          : previous?.checkIn,
      checkOut: type != 'CHECK_IN' && row['check_out'] != null
          ? _time(row['check_out'], zone)
          : previous?.checkOut,
    );
  }

  static DateTime _time(Object? value, String zone) {
    if (value is! String) {
      throw const FormatException('Invalid correction time.');
    }
    final parsed = DateTime.parse(value);
    return parsed.isUtc
        ? parsed.toLocal()
        : DateTime.parse('$value$zone').toLocal();
  }
}
