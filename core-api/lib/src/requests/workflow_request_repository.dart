import '../context/active_business_context.dart';
import '../pagination/page_result.dart';
import '../result/result.dart';
import 'request_contracts.dart';
import 'workflow_request.dart';
import 'workflow_request_draft.dart';

abstract interface class WorkflowRequestRepository<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft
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

  Future<Result<List<WorkflowOverrideExecutor>>> overrideExecutors(
    int employeeId,
  );

  Future<Result<int?>> applicantSendBackTarget(int workflowId);

  Future<Result<T>> findByWorkflow(int workflowId);
}
