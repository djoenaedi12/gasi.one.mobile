import 'package:gasione_core_api/gasione_core_api.dart';

import 'attendance_shift.dart';

abstract interface class AttendanceScheduleRepository {
  Future<Result<AttendanceShift?>> findForDate({
    required int employeeId,
    required DateTime date,
  });
}
