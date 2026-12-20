import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../../shared/attendance/data/attendance_shift_model.dart';
import '../../../../shared/attendance/domain/attendance_record.dart';
import '../../../../shared/attendance/domain/attendance_record_repository.dart';
import '../../../../shared/attendance/domain/attendance_shift.dart';
import '../../domain/attendance_calendar.dart';
import '../../domain/team/team_attendance.dart';
import '../attendance_correction_times_model.dart';

typedef _DailySchedule = ({AttendanceShift? shift, bool overridePublicHoliday});

final class TeamAttendanceRepositoryImpl implements TeamAttendanceRepository {
  TeamAttendanceRepositoryImpl({
    required this.api,
    required this.references,
    required this.records,
  });

  final RequestApi api;
  final RequestReferenceRepository references;
  final AttendanceTeamRecordRepository records;

  // The existing schedule endpoint accepts one employee. Leave headroom
  // within the server's 10 requests/second rate limit until bulk is available.
  static const _scheduleInterval = Duration(milliseconds: 200);

  @override
  Future<Result<TeamAttendanceSnapshot>> loadToday({
    required ActiveBusinessContext active,
    required DateTime now,
    required bool Function() isCancelled,
  }) async {
    final employees = <int, EmployeeIdentity>{};
    var page = 0;
    while (true) {
      if (isCancelled() || !_sameSession(active)) {
        return const FailureResult(CancelledFailure());
      }
      final result = await references.list(
        RequestReferenceKind.subordinate,
        page: page,
        size: 100,
        filters: {
          'subordinate': active.employee.id,
          'subordinateLevel': 1,
          'active': '1',
          'sort': 'id,ASC',
        },
      );
      if (result case FailureResult(:final failure)) {
        return FailureResult(failure);
      }
      final data = (result as Success<PageResult<RequestReference>>).data;
      for (final reference in data.content) {
        if (reference.id == active.employee.id) continue;
        employees[reference.id] = EmployeeIdentity(
          id: reference.id,
          name: reference.label,
          number: reference.code,
        );
      }
      if (!data.hasNext) break;
      if (data.content.isEmpty || data.page != page) {
        return const FailureResult(UnknownFailure());
      }
      page++;
    }
    if (isCancelled() || !_sameSession(active)) {
      return const FailureResult(CancelledFailure());
    }
    if (employees.isEmpty) {
      return Success(TeamAttendanceSnapshot(now: now, members: []));
    }

    final date = DateTime(now.year, now.month, now.day);
    final dateKey = date.toIso8601String().split('T').first;
    final ids = employees.keys.toSet();
    final (transactions, corrections, flexHours, holidays) = await (
      records.findForEmployeesOnDate(employeeIds: ids, date: date),
      requestResult(() => _readCorrections(active, ids, dateKey)),
      requestResult(() => _readFlexHours(active, ids, date, dateKey)),
      requestResult(
        () => _readPages(active, '/api/v1/public-holiday', {
          'date.gte': dateKey,
          'date.lte': dateKey,
        }),
      ),
    ).wait;
    if (isCancelled() || !_sameSession(active)) {
      return const FailureResult(CancelledFailure());
    }
    for (final result in [transactions, corrections, flexHours, holidays]) {
      if (result case FailureResult(:final failure)) {
        return FailureResult(failure);
      }
    }

    // Load the per-employee schedule only after the bulk requests complete.
    final schedules = await _readSchedules(
      active,
      ids,
      date,
      dateKey,
      isCancelled,
    );
    if (isCancelled() || !_sameSession(active)) {
      return const FailureResult(CancelledFailure());
    }
    final byEmployee =
        (transactions as Success<Map<int, AttendanceRecord>>).data;
    final corrected =
        (corrections as Success<Map<int, AttendanceCorrectionTimes>>).data;
    final effectiveFlex =
        (flexHours as Success<Map<int, AttendanceShift>>).data;
    final holidayRows = (holidays as Success<List<Map<String, dynamic>>>).data;
    final holiday = holidayRows
        .where((row) => row['date'] == dateKey)
        .firstOrNull;

    final members =
        employees.values.map((employee) {
          final schedule = schedules[employee.id];
          final original = byEmployee[employee.id] ?? const AttendanceRecord();
          final actual = corrected[employee.id]?.apply(original) ?? original;
          return TeamAttendanceMember(
            employee: employee,
            scheduleUnavailable: schedule == null,
            entry: AttendanceLogEntry(
              record: actual.withShift(
                effectiveFlex[employee.id] ?? schedule?.shift,
              ),
              holiday: holiday == null || schedule == null
                  ? null
                  : AttendanceHoliday(
                      isObserved: !schedule.overridePublicHoliday,
                      description: holiday['description'] as String?,
                      isCollectiveLeave:
                          holiday['holiday_type'] == 'COLLECTIVE_LEAVE',
                    ),
            ),
          );
        }).toList()..sort(
          (a, b) => a.employee.name.toLowerCase().compareTo(
            b.employee.name.toLowerCase(),
          ),
        );
    return Success(TeamAttendanceSnapshot(now: now, members: members));
  }

  Future<Map<int, _DailySchedule>> _readSchedules(
    ActiveBusinessContext active,
    Set<int> employeeIds,
    DateTime date,
    String dateKey,
    bool Function() isCancelled,
  ) async {
    final schedules = <int, _DailySchedule>{};
    for (final employeeId in employeeIds) {
      await Future<void>.delayed(_scheduleInterval);
      if (isCancelled() || !_sameSession(active)) break;
      final result = await requestResult<_DailySchedule>(() async {
        final rows = requestObjects(
          await api.get(
            '/api/v1/employee/schedule/generateShiftWithSchedule',
            query: {
              'employee': employeeId,
              'dateFrom': dateKey,
              'dateTo': dateKey,
            },
          ),
        );
        final row = rows.where((row) => row['date'] == dateKey).firstOrNull;
        if (row == null) return (shift: null, overridePublicHoliday: false);
        if (!row.containsKey('shift') || !row.containsKey('schedule')) {
          throw const FormatException('Missing shift or schedule.');
        }
        final schedule = row['schedule'];
        return (
          shift: AttendanceShiftModel.decode(
            row['shift'],
            date: date,
            timezone: active.serverTimezone,
          ),
          overridePublicHoliday:
              schedule is Map && schedule['override_public_holiday'] == true,
        );
      });
      if (result case Success(:final data)) {
        schedules[employeeId] = data;
      } else if (result case FailureResult(failure: RateLimitFailure())) {
        // Preserve the roster with unavailable schedules and avoid additional
        // requests when the transport has exhausted its rate-limit retries.
        break;
      }
    }
    return schedules;
  }

  Future<Map<int, AttendanceCorrectionTimes>> _readCorrections(
    ActiveBusinessContext active,
    Set<int> employeeIds,
    String dateKey,
  ) async {
    final result = <int, AttendanceCorrectionTimes>{};
    final rows = await _readPages(active, '/api/v1/attendance/correction', {
      'workflowStatus': WorkflowStatus.approved.wireValue,
      'attendanceDate.gte': dateKey,
      'attendanceDate.lte': dateKey,
    });
    for (final row in rows) {
      if (row['workflow_status'] != WorkflowStatus.approved.wireValue ||
          row['attendance_date'] != dateKey) {
        continue;
      }
      final id = _targetEmployeeId(row);
      if (!employeeIds.contains(id)) continue;
      result[id] = AttendanceCorrectionTimesModel.merge(
        row,
        active.serverTimezone,
        result[id],
      );
    }
    return result;
  }

  Future<Map<int, AttendanceShift>> _readFlexHours(
    ActiveBusinessContext active,
    Set<int> employeeIds,
    DateTime date,
    String dateKey,
  ) async {
    final result = <int, AttendanceShift>{};
    final rows = await _readPages(active, '/api/v1/attendance/flex-hour', {
      'workflowStatus': WorkflowStatus.approved.wireValue,
      'effectiveDate.lte': dateKey,
      'expiryDate.gte': dateKey,
    });
    for (final row in rows) {
      if (row['workflow_status'] != WorkflowStatus.approved.wireValue) continue;
      final start = requestString(row, 'effective_date');
      final end = row['expiry_date'] as String?;
      if (start.compareTo(dateKey) > 0 ||
          (end != null && end.compareTo(dateKey) < 0)) {
        continue;
      }
      final id = _targetEmployeeId(row);
      if (!employeeIds.contains(id)) continue;
      final shift = AttendanceShiftModel.decode(
        row['shift'],
        date: date,
        timezone: active.serverTimezone,
      );
      if (shift != null) result[id] = shift;
    }
    return result;
  }

  int _targetEmployeeId(Map<String, dynamic> row) {
    final employee = row['assignment'] == true
        ? row['assignee']
        : row['employee'];
    if (employee is Map && employee['id'] is int) return employee['id'] as int;
    throw const FormatException('Missing attendance request employee.');
  }

  Future<List<Map<String, dynamic>>> _readPages(
    ActiveBusinessContext active,
    String path,
    Map<String, Object?> filters,
  ) async {
    final rows = <Map<String, dynamic>>[];
    var page = 0;
    while (true) {
      if (!_sameSession(active)) {
        throw const ApiException(ApiExceptionType.cancelled);
      }
      final data = requestPage(
        await api.get(
          path,
          query: {...filters, 'page': page, 'size': 100, 'sort': 'id,ASC'},
        ),
        (row) => row,
      );
      rows.addAll(data.content);
      if (!data.hasNext) return rows;
      if (data.content.isEmpty || data.page != page) {
        throw const FormatException('Invalid team attendance pagination.');
      }
      page++;
    }
  }

  bool _sameSession(ActiveBusinessContext active) {
    final current = api.context.activeContext;
    return current?.sessionId == active.sessionId &&
        current?.company.code == active.company.code &&
        current?.company.baseUrl == active.company.baseUrl &&
        current?.employee.id == active.employee.id;
  }
}
