import 'package:gasione_core_api/gasione_core_api.dart';

import 'attendance_record.dart';

abstract interface class AttendanceRecordRepository {
  Future<Result<List<int>>> downloadAttachment(RequestAttachment attachment);

  Future<Result<AttendanceRecord>> findForDate({
    required int employeeId,
    required DateTime date,
  });

  Future<Result<Map<DateTime, AttendanceRecord>>> findForPeriod({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
  });
}

/// Reads one day's transactions for multiple employees in a bounded query.
abstract interface class AttendanceTeamRecordRepository {
  Future<Result<Map<int, AttendanceRecord>>> findForEmployeesOnDate({
    required Set<int> employeeIds,
    required DateTime date,
  });
}
