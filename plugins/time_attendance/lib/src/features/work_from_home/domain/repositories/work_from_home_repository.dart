import 'package:gasione_core_api/gasione_core_api.dart';

import '../entities/work_from_home.dart';
import '../entities/work_from_home_draft.dart';

abstract interface class WorkFromHomeRepository
    implements WorkflowRequestRepository<WorkFromHome, WorkFromHomeDraft> {
  Future<Result<double>> calculateDuration({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
  });
}
