import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../domain/attendance_record.dart';
import '../domain/attendance_record_repository.dart';
import '../domain/attendance_shift.dart';
import 'attendance_attachment_model.dart';
import 'attendance_shift_model.dart';

final class AttendanceRecordRepositoryImpl
    implements AttendanceRecordRepository, AttendanceTeamRecordRepository {
  AttendanceRecordRepositoryImpl(this.api);

  final RequestApi api;

  @override
  Future<Result<List<int>>> downloadAttachment(RequestAttachment attachment) =>
      requestResult(() {
        final endpoint = attachment.id == legacyAttendanceAttachmentId
            ? '/api/v1/file/download'
            : '/api/v1/media/downloadByName';
        return api.bytes('$endpoint/${Uri.encodeComponent(attachment.name)}');
      });

  @override
  Future<Result<AttendanceRecord>> findForDate({
    required int employeeId,
    required DateTime date,
  }) => requestResult(() async {
    final records = await _readRecords(
      employeeId: employeeId,
      dateFrom: date,
      dateTo: date,
      dateFilters: {'attendanceDate': _dateKey(date)},
    );
    return records[_dateOnly(date)] ?? const AttendanceRecord();
  });

  @override
  Future<Result<Map<DateTime, AttendanceRecord>>> findForPeriod({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
  }) => requestResult(
    () => _readRecords(
      employeeId: employeeId,
      dateFrom: dateFrom,
      dateTo: dateTo,
      dateFilters: {
        'attendanceDate.gte': _dateKey(dateFrom),
        'attendanceDate.lte': _dateKey(dateTo),
      },
    ),
  );

  @override
  Future<Result<Map<int, AttendanceRecord>>> findForEmployeesOnDate({
    required Set<int> employeeIds,
    required DateTime date,
  }) => requestResult(() async {
    if (employeeIds.isEmpty) return const {};
    final active = _requireContext();
    final ids = employeeIds.toList(growable: false);
    final records = <int, AttendanceRecord>{};
    // Bound URL size while still retrieving many employees per request.
    const batchSize = 100;
    for (var offset = 0; offset < ids.length; offset += batchSize) {
      final batch = ids.skip(offset).take(batchSize).toSet();
      final days = await _readEmployeeRecords(
        active: active,
        employeeIds: batch,
        employeeFilter: batch.toList(),
        dateFrom: date,
        dateTo: date,
        dateFilters: {'attendanceDate': _dateKey(date)},
      );
      for (final entry in days.entries) {
        if (entry.value[_dateOnly(date)] case final record?) {
          records[entry.key] = record;
        }
      }
    }
    return Map.unmodifiable(records);
  });

  Future<Map<DateTime, AttendanceRecord>> _readRecords({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
    required Map<String, Object?> dateFilters,
  }) async {
    final records = await _readEmployeeRecords(
      active: _requireContext(),
      employeeIds: {employeeId},
      employeeFilter: employeeId,
      dateFrom: dateFrom,
      dateTo: dateTo,
      dateFilters: dateFilters,
    );
    return records[employeeId] ?? const {};
  }

  ActiveBusinessContext _requireContext() =>
      api.context.activeContext ??
      (throw const ApiException(ApiExceptionType.cancelled));

  Future<Map<int, Map<DateTime, AttendanceRecord>>> _readEmployeeRecords({
    required ActiveBusinessContext active,
    required Set<int> employeeIds,
    required Object employeeFilter,
    required DateTime dateFrom,
    required DateTime dateTo,
    required Map<String, Object?> dateFilters,
  }) async {
    final fromKey = _dateKey(dateFrom);
    final toKey = _dateKey(dateTo);
    final employees = <int, Map<DateTime, _AttendanceDay>>{};
    var page = 0;
    while (true) {
      final current = api.context.activeContext;
      if (current?.sessionId != active.sessionId ||
          current?.company.baseUrl != active.company.baseUrl ||
          current?.company.code != active.company.code ||
          current?.employee.id != active.employee.id) {
        throw const ApiException(ApiExceptionType.cancelled);
      }
      final result = requestPage(
        await api.get(
          '/api/v1/attendance',
          query: {
            'employee.id': employeeFilter,
            ...dateFilters,
            'page': page,
            'size': 100,
            'sort': 'attendanceRecord,ASC',
          },
        ),
        (row) => row,
      );
      for (final row in result.content) {
        final dateKey = row['attendance_date'];
        if (dateKey is! String ||
            dateKey.compareTo(fromKey) < 0 ||
            dateKey.compareTo(toKey) > 0) {
          continue;
        }
        final status = row['attendance_status'];
        if (status != 'CHECK_IN' && status != 'CHECK_OUT') continue;
        final employee = row['employee'];
        final employeeId = employee is Map
            ? employee['id']
            : employeeIds.length == 1
            ? employeeIds.single
            : null;
        if (employeeId is! int) {
          if (employeeFilter is int) continue;
          throw const FormatException('Missing attendance employee.');
        }
        if (!employeeIds.contains(employeeId)) continue;
        final date = _dateOnly(DateTime.parse(dateKey));
        final time = _recordTime(
          requestString(row, 'attendance_record'),
          active.serverTimezone,
        );
        employees
            .putIfAbsent(employeeId, () => {})
            .putIfAbsent(date, _AttendanceDay.new)
            .add(
              row,
              time,
              isCheckIn: status == 'CHECK_IN',
              date: date,
              timezone: active.serverTimezone,
            );
      }
      if (!result.hasNext) {
        return {
          for (final employee in employees.entries)
            employee.key: Map.unmodifiable({
              for (final day in employee.value.entries)
                day.key: day.value.record,
            }),
        };
      }
      if (result.content.isEmpty || result.page != page) {
        throw const FormatException('Invalid attendance pagination.');
      }
      page++;
    }
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String _dateKey(DateTime date) => date.toIso8601String().split('T').first;

DateTime _recordTime(String value, String serverTimezone) {
  final parsed = DateTime.parse(value);
  // Attendance transactions without an offset are stored in server time.
  return parsed.isUtc
      ? parsed.toLocal()
      : DateTime.parse('$value$serverTimezone').toLocal();
}

/// Aggregates transactions by their attendance date, including overnight shifts.
final class _AttendanceDay {
  AttendanceTransaction? _checkIn;
  AttendanceTransaction? _checkOut;
  AttendanceTransaction? _latest;
  AttendanceRecordStatus _status = AttendanceRecordStatus.notCheckedIn;
  AttendanceShift? _checkInShift;
  AttendanceShift? _checkOutShift;

  AttendanceRecord get record => AttendanceRecord(
    checkInTransaction: _checkIn,
    checkOutTransaction: _checkOut,
    latestTransaction: _latest,
    shift: _checkInShift ?? _checkOutShift,
    status: _status,
  );

  void add(
    Map<String, dynamic> row,
    DateTime time, {
    required bool isCheckIn,
    required DateTime date,
    required String timezone,
  }) {
    final workingLocation = row['working_location'];
    final transaction = AttendanceTransaction(
      time: time,
      workingLocation: workingLocation is Map
          ? _nonEmptyString(workingLocation['name'])
          : null,
      location: normalizeAttendanceAddress(
        _nonEmptyString(row['location_str']),
      ),
      attachments: AttendanceAttachmentModel.decode(row, time),
    );
    if (_latest == null || !time.isBefore(_latest!.time)) {
      _latest = transaction;
      _status = isCheckIn
          ? AttendanceRecordStatus.checkedIn
          : AttendanceRecordStatus.checkedOut;
    }
    final shift = AttendanceShiftModel.decode(
      row['shift'],
      date: date,
      timezone: timezone,
    );
    if (isCheckIn) {
      if (_checkIn == null || time.isBefore(_checkIn!.time)) {
        _checkIn = transaction;
        _checkInShift = shift ?? _checkInShift;
      } else {
        _checkInShift ??= shift;
      }
    } else if (_checkOut == null || time.isAfter(_checkOut!.time)) {
      _checkOut = transaction;
      _checkOutShift = shift ?? _checkOutShift;
    } else {
      _checkOutShift ??= shift;
    }
  }

  static String? _nonEmptyString(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;
}
