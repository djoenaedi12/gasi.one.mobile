import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../domain/attendance_schedule_repository.dart';
import '../domain/attendance_shift.dart';
import 'attendance_shift_model.dart';

final class AttendanceScheduleRepositoryImpl
    implements AttendanceScheduleRepository {
  AttendanceScheduleRepositoryImpl(this.api);

  final RequestApi api;

  @override
  Future<Result<AttendanceShift?>> findForDate({
    required int employeeId,
    required DateTime date,
  }) async {
    final active = api.context.activeContext;
    if (active == null) return const FailureResult(CancelledFailure());
    final dateKey = date.toIso8601String().split('T').first;
    final timezone = active.serverTimezone;

    // Both lookups are independent. An approved Flex Hour overrides the
    // regular employee schedule, as in the attendance check-in flow.
    final (schedule, flexHour) = await (
      requestResult(
        () async => AttendanceShiftModel.decode(
          await api.get(
            '/api/v1/employee/schedule/getShift',
            query: {'employee': employeeId, 'date': dateKey},
          ),
          date: date,
          timezone: timezone,
        ),
      ),
      requestResult(() async {
        final rows = requestObjects(
          await api.get(
            '/api/v1/attendance/flex-hour/getbyemployeeworkflowstatusanddate',
            query: {
              'employee': employeeId,
              'workflowStatus': [WorkflowStatus.approved.wireValue],
              'effectiveDate': dateKey,
              'expiryDate': dateKey,
            },
          ),
        );
        for (final row in rows) {
          final shift = AttendanceShiftModel.decode(
            row['shift'],
            date: date,
            timezone: timezone,
          );
          if (shift != null) return shift;
        }
        return null;
      }),
    ).wait;

    if (flexHour case Success<AttendanceShift?>(data: final shift?)) {
      return Success(shift);
    }
    if (schedule case Success<AttendanceShift?>(data: null)
        when flexHour is FailureResult<AttendanceShift?>) {
      return flexHour;
    }
    return schedule;
  }
}
