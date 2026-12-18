import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../shared/requests/domain/attendance_request_query.dart';
import '../../../../shared/requests/domain/attendance_request_repository.dart';
import '../entities/work_from_home.dart';
import '../entities/work_from_home_draft.dart';

String workFromHomeStatusFilterKey(RequestMode mode) =>
    attendanceStatusFilterKey(mode);
Map<String, Object?> workFromHomePendingFilters(RequestMode mode) =>
    attendancePendingFilters(mode);
bool workFromHomeShowsApprovalHistory(RequestQuery query) =>
    attendanceShowsApprovalHistory(query);

abstract interface class WorkFromHomeRepository
    implements AttendanceRequestRepository<WorkFromHome, WorkFromHomeDraft> {
  Future<Result<double>> calculateDuration({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
  });
}
