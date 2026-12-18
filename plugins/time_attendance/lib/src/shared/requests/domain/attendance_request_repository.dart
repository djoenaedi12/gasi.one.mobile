import 'package:gasione_core_api/gasione_core_api.dart';

import 'attendance_request.dart';
import 'attendance_request_draft.dart';

abstract interface class AttendanceRequestRepository<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft
>
    implements RequestRepository<T, D> {
  Future<Result<void>> cancel(T request);

  Future<Result<List<WorkflowApprovalNode>>> approvalFlow(int requestId);

  Future<Result<PageResult<EmployeeIdentity>>> approvalOwners({
    required int nodeId,
    required int workflowId,
    required int page,
    required int size,
  });

  Future<Result<List<CustomFieldDefinition>>> customFields();

  Future<Result<List<AttendanceRequestExecutor>>> overrideExecutors(
    int employeeId,
  );

  Future<Result<int?>> applicantSendBackTarget(int workflowId);

  Future<Result<T>> findByWorkflow(int workflowId);
}
