import 'package:gasione_core_api/gasione_core_api.dart';

import 'attendance_record.dart';

abstract interface class AttendanceRecordRepository {
  Future<Result<AttendanceRecord>> findForDate({
    required int employeeId,
    required DateTime date,
  });
}
