import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../shared/attendance/data/attendance_shift_model.dart';
import '../../../shared/attendance/domain/attendance_shift.dart';
import '../domain/attendance_calendar.dart';
import 'attendance_correction_times_model.dart';

final class AttendanceCalendarRepositoryImpl
    implements AttendanceCalendarRepository {
  AttendanceCalendarRepositoryImpl(this.api);

  final RequestApi api;

  @override
  Future<Result<AttendanceCalendar>> findForPeriod({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
    required DateTime now,
  }) async {
    final active = api.context.activeContext;
    if (active == null) return const FailureResult(CancelledFailure());
    final today = DateTime(now.year, now.month, now.day);
    final elapsedEnd = dateTo.isAfter(today) ? today : dateTo;
    final from = _date(dateFrom);
    final to = _date(dateTo);
    final elapsedTo = _date(elapsedEnd);
    final scheduleQuery = {
      'employee': employeeId,
      'dateFrom': from,
      'dateTo': to,
    };

    final (
      shiftsResult,
      schedulesResult,
      holidaysResult,
      flexResult,
      correctionsResult,
    ) = await (
      requestResult(
        () => _objects(
          '/api/v1/employee/schedule/generateShiftSchedule',
          scheduleQuery,
        ),
      ),
      requestResult(
        () => _objects(
          '/api/v1/employee/schedule/generateSchedule',
          scheduleQuery,
        ),
      ),
      requestResult(
        () => _pages(active, '/api/v1/public-holiday', {
          'date.gte': from,
          'date.lte': to,
        }, sort: 'date,ASC'),
      ),
      requestResult(
        () => _objects(
          '/api/v1/attendance/flex-hour/getbyemployeeworkflowstatusanddate',
          {
            'employee': employeeId,
            'workflowStatus': [WorkflowStatus.approved.wireValue],
            'effectiveDate': from,
            'expiryDate': to,
          },
        ),
      ),
      requestResult(
        () => _pages(active, '/api/v1/attendance/correction', {
          'employee.id': employeeId,
          'workflowStatus': WorkflowStatus.approved.wireValue,
          'attendanceDate.gte': from,
          'attendanceDate.lte': elapsedTo,
        }, sort: 'id,ASC'),
      ),
    ).wait;

    for (final result in [
      shiftsResult,
      schedulesResult,
      holidaysResult,
      flexResult,
      correctionsResult,
    ]) {
      if (result case FailureResult(:final failure)) {
        return FailureResult(failure);
      }
    }

    return requestResult(() async {
      _checkSession(active);
      return _decodeCalendar(
        active,
        dateFrom: dateFrom,
        dateTo: dateTo,
        elapsedEnd: elapsedEnd,
        shiftRows: (shiftsResult as Success<List<Map<String, dynamic>>>).data,
        scheduleRows:
            (schedulesResult as Success<List<Map<String, dynamic>>>).data,
        holidays: (holidaysResult as Success<List<Map<String, dynamic>>>).data,
        flexRows: (flexResult as Success<List<Map<String, dynamic>>>).data,
        corrections:
            (correctionsResult as Success<List<Map<String, dynamic>>>).data,
      );
    });
  }

  AttendanceCalendar _decodeCalendar(
    ActiveBusinessContext active, {
    required DateTime dateFrom,
    required DateTime dateTo,
    required DateTime elapsedEnd,
    required List<Map<String, dynamic>> shiftRows,
    required List<Map<String, dynamic>> scheduleRows,
    required List<Map<String, dynamic>> holidays,
    required List<Map<String, dynamic>> flexRows,
    required List<Map<String, dynamic>> corrections,
  }) {
    final shifts = <DateTime, AttendanceShift>{};
    for (final row in shiftRows) {
      final date = _day(row['date']);
      final shift = AttendanceShiftModel.decode(
        row['shift'],
        date: date,
        timezone: active.serverTimezone,
      );
      if (shift != null) shifts[date] = shift;
    }

    // Flex Hour can change the working hours and day-off flag.
    for (final row in flexRows) {
      final start = _day(row['effective_date']);
      final end = row['expiry_date'] == null
          ? dateTo
          : _day(row['expiry_date']);
      for (
        var date = start.isBefore(dateFrom) ? dateFrom : start;
        !date.isAfter(end) && !date.isAfter(dateTo);
        date = DateTime(date.year, date.month, date.day + 1)
      ) {
        final shift = AttendanceShiftModel.decode(
          row['shift'],
          date: date,
          timezone: active.serverTimezone,
        );
        if (shift != null) shifts[date] = shift;
      }
    }

    final holidayOverrides = {
      for (final row in scheduleRows)
        if (row['schedule'] case final Map schedule
            when schedule['override_public_holiday'] == true)
          _day(row['date']),
    };
    final holidayByDate = <DateTime, AttendanceHoliday>{};
    for (final row in holidays) {
      final date = _day(row['date']);
      if (date.isBefore(dateFrom) || date.isAfter(dateTo)) continue;
      final description = row['description'];
      holidayByDate[date] = AttendanceHoliday(
        isObserved: !holidayOverrides.contains(date),
        description: description is String && description.trim().isNotEmpty
            ? description.trim()
            : null,
        isCollectiveLeave: row['holiday_type'] == 'COLLECTIVE_LEAVE',
      );
    }

    // Multiple approved corrections can update different punches on one date.
    final correctionsByDate = <DateTime, AttendanceCorrectionTimes>{};
    for (final row in corrections) {
      if (row['workflow_status'] != WorkflowStatus.approved.wireValue) continue;
      final date = _day(row['attendance_date']);
      if (date.isBefore(dateFrom) || date.isAfter(elapsedEnd)) continue;
      correctionsByDate[date] = AttendanceCorrectionTimesModel.merge(
        row,
        active.serverTimezone,
        correctionsByDate[date],
      );
    }

    return AttendanceCalendar(
      shifts: Map.unmodifiable({
        for (final entry in shifts.entries)
          if (!entry.key.isBefore(dateFrom) && !entry.key.isAfter(dateTo))
            entry.key: entry.value,
      }),
      holidays: Map.unmodifiable(holidayByDate),
      corrections: Map.unmodifiable(correctionsByDate),
    );
  }

  Future<List<Map<String, dynamic>>> _objects(
    String path,
    Map<String, Object?> query,
  ) async => requestObjects(await api.get(path, query: query));

  Future<List<Map<String, dynamic>>> _pages(
    ActiveBusinessContext active,
    String path,
    Map<String, Object?> filters, {
    required String sort,
  }) async {
    final rows = <Map<String, dynamic>>[];
    var page = 0;
    while (true) {
      _checkSession(active);
      final result = requestPage(
        await api.get(
          path,
          query: {...filters, 'page': page, 'size': 100, 'sort': sort},
        ),
        (row) => row,
      );
      rows.addAll(result.content);
      if (!result.hasNext) return rows;
      if (result.content.isEmpty || result.page != page) {
        throw const FormatException('Invalid attendance calendar pagination.');
      }
      page++;
    }
  }

  void _checkSession(ActiveBusinessContext active) {
    final current = api.context.activeContext;
    if (current?.sessionId != active.sessionId ||
        current?.company.code != active.company.code ||
        current?.company.baseUrl != active.company.baseUrl ||
        current?.employee.id != active.employee.id) {
      throw const ApiException(ApiExceptionType.cancelled);
    }
  }

  static String _date(DateTime date) => date.toIso8601String().split('T').first;

  static DateTime _day(Object? value) {
    if (value is! String) {
      throw const FormatException('Invalid attendance date.');
    }
    final date = DateTime.parse(value);
    return DateTime(date.year, date.month, date.day);
  }
}
