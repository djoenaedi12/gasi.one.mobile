import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../domain/attendance_record.dart';
import '../domain/attendance_record_repository.dart';

final class AttendanceRecordRepositoryImpl
    implements AttendanceRecordRepository {
  AttendanceRecordRepositoryImpl(this.api);

  final RequestApi api;

  @override
  Future<Result<AttendanceRecord>> findForDate({
    required int employeeId,
    required DateTime date,
  }) => requestResult(() async {
    final active = api.context.activeContext;
    if (active == null) throw const ApiException(ApiExceptionType.cancelled);
    final dateKey = date.toIso8601String().split('T').first;
    DateTime? checkIn;
    DateTime? checkOut;
    var page = 0;
    while (true) {
      final current = api.context.activeContext;
      if (current?.sessionId != active.sessionId ||
          current?.company.baseUrl != active.company.baseUrl ||
          current?.company.code != active.company.code) {
        throw const ApiException(ApiExceptionType.cancelled);
      }
      final result = requestPage(
        await api.get(
          '/api/v1/attendance',
          query: {
            'employee.id': employeeId,
            'attendanceDate': dateKey,
            'page': page,
            'size': 100,
            'sort': 'attendanceRecord,ASC',
          },
        ),
        (row) => row,
      );
      for (final row in result.content) {
        if (row['attendance_date'] != dateKey) continue;
        if (row['employee'] case final Map employee
            when employee['id'] != employeeId) {
          continue;
        }
        final status = row['attendance_status'];
        if (status != 'CHECK_IN' && status != 'CHECK_OUT') continue;
        final time = _recordTime(
          requestString(row, 'attendance_record'),
          active.serverTimezone,
        );
        if (status == 'CHECK_IN') {
          if (checkIn == null || time.isBefore(checkIn)) checkIn = time;
        } else if (checkOut == null || time.isAfter(checkOut)) {
          checkOut = time;
        }
      }
      if (!result.hasNext) {
        return AttendanceRecord(checkIn: checkIn, checkOut: checkOut);
      }
      if (result.content.isEmpty || result.page != page) {
        throw const FormatException('Invalid attendance pagination.');
      }
      page++;
    }
  });

  static DateTime _recordTime(String value, String serverTimezone) {
    final parsed = DateTime.parse(value);
    // Attendance transactions without an offset are stored in server time.
    return parsed.isUtc
        ? parsed.toLocal()
        : DateTime.parse('$value$serverTimezone').toLocal();
  }
}
