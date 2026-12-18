import 'package:gasione_core_api/gasione_core_api.dart';

import 'request_api.dart';

final class ApiWorkflowReferenceRepository
    implements WorkflowReferenceRepository {
  ApiWorkflowReferenceRepository(this.api);
  final RequestApi api;

  @override
  Future<Result<PageResult<EmployeeIdentity>>> owners({
    required int nodeId,
    required int workflowId,
    required int page,
    required int size,
  }) => requestResult(
    () async => requestPage(
      await api.get(
        '/api/v1/workflow/node/owner/getowner-employee',
        query: {
          'node': nodeId,
          'workflow': workflowId,
          'page': page,
          'size': size,
        },
      ),
      requestEmployee,
    ),
  );

  @override
  Future<Result<List<WorkflowNode>>> overrideNodes({
    required int employeeId,
    required String routeType,
  }) => requestResult(
    () async => [
      for (final row in requestObjects(
        await api.get(
          '/api/v1/workflow/node/getoverridenode',
          query: {'employee': employeeId, 'routeType': routeType},
        ),
      ))
        WorkflowNode(
          id: requestInt(row, 'id'),
          name: row['name'] as String? ?? '',
          editable: row['editable'] == true,
          ownerType: row['node_owner_type'] as String?,
          ownerIds: [
            for (final owner in requestObjects(row['node_owners'] ?? []))
              requestInt(owner, 'owner_id'),
          ],
        ),
    ],
  );
  @override
  Future<Result<List<WorkflowHistoryEntry>>> sendBackTargets(int workflowId) =>
      requestResult(
        () async => [
          for (final row in requestObjects(
            await api.get('/api/v1/workflow/detail/send-back/$workflowId'),
          ))
            WorkflowHistoryEntry(
              id: requestInt(row, 'id'),
              status: row['workflow_status'] == null
                  ? null
                  : WorkflowStatus.parse(requestString(row, 'workflow_status')),
              executor: row['executor'] == null
                  ? null
                  : requestEmployee(requestObject(row['executor'])),
              executedAt: row['executed_date'] == null
                  ? null
                  : DateTime.parse(requestString(row, 'executed_date')),
              remark: row['remark'] as String?,
            ),
        ],
      );
}
