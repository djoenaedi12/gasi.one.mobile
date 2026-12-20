import 'package:flutter/foundation.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import 'api_request_custom_field_repository.dart';
import 'api_request_repository.dart';
import 'api_workflow_reference_repository.dart';
import 'request_api.dart';

/// Standard request endpoints and workflow operations shared by feature repositories.
class ApiWorkflowRequestRepository<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft
>
    implements WorkflowRequestRepository<T, D> {
  ApiWorkflowRequestRepository({
    required this.api,
    required this.endpoint,
    required this.entityType,
    required this.routeType,
    required this.decode,
    required Map<String, Object?> Function(D, WorkflowAction) encode,
    required this.encodeCancellation,
    String? periodFromQuery,
    String? periodToQuery,
    Map<String, Object?> Function(RequestQuery)? encodeQuery,
    String Function(RequestQuery)? listEndpoint,
    Map<String, Object?> Function(WorkflowCommand)? encodeWorkflow,
  }) : _requests = ApiRequestRepository(
         api: api,
         endpoint: endpoint,
         decode: decode,
         encodeDraft: encode,
         encodeWorkflow: encodeWorkflow,
         listEndpoint:
             listEndpoint ??
             (query) => requestShowsApprovalHistory(query)
                 ? '$endpoint/approval/history'
                 : query.mode == RequestMode.approval
                 ? '$endpoint/approval/pending'
                 : endpoint,
         encodeQuery:
             encodeQuery ??
             (query) {
               final active = api.context.activeContext;
               if (active == null) {
                 throw StateError('No active business context.');
               }
               final filters = Map<String, Object?>.from(query.filters)
                 ..remove('statusFilter')
                 ..remove('approvalStatusFilter')
                 ..remove('periodFrom')
                 ..remove('periodTo')
                 ..remove('periodPreset')
                 ..removeWhere(
                   (key, _) => RequestEmployeeFilter.keys.contains(key),
                 );
               final statuses = _apiStatuses(
                 query.filters[requestStatusFilterKey(query.mode)],
               );
               final employees = RequestEmployeeFilter.read(query);
               return {
                 ...filters,
                 if (query.mode == RequestMode.approval)
                   'executor': active.employee.id,
                 if (query.search.trim().isNotEmpty)
                   'requestNo.like': query.search.trim(),
                 if (query.mode == RequestMode.submission &&
                     statuses.isNotEmpty)
                   'workflowStatus.in': statuses,
                 if (requestShowsApprovalHistory(query) && statuses.isNotEmpty)
                   'executedWorkflowStatus': statuses,
                 if (employees.isNotEmpty)
                   if (query.mode == RequestMode.approval)
                     'employee.id': [
                       for (final employee in employees) employee.id,
                     ]
                   else
                     'employee': employees.single.id,
                 if (periodFromQuery != null &&
                     query.filters['periodFrom'] is String)
                   periodFromQuery: query.filters['periodFrom'],
                 if (periodToQuery != null &&
                     query.filters['periodTo'] is String)
                   periodToQuery: query.filters['periodTo'],
               };
             },
       );

  final String endpoint;
  final String entityType;
  final String routeType;
  final T Function(Map<String, dynamic>) decode;
  final Map<String, Object?> Function(T) encodeCancellation;
  final RequestApi api;
  final ApiRequestRepository<T, D> _requests;

  static List<String> _apiStatuses(Object? raw) {
    final selected = _selectedStatuses(raw);
    return [
      for (final status in selected)
        ...switch (status) {
          'PENDING' => const ['SUBMITTED', 'APPROVAL_PROCESS', 'SENDBACKED'],
          'CANCELLED' => const ['CANCELLED', 'REVOKED'],
          _ => [status],
        },
    ];
  }

  static Set<String> _selectedStatuses(Object? raw) => raw is List
      ? {for (final value in raw.whereType<String>()) value}
      : const {};

  @override
  Future<Result<PageResult<T>>> list(RequestQuery query) =>
      _requests.list(query);

  @override
  Future<Result<T>> find(int id) async {
    final result = await _requests.find(id);
    if (result case Success<T>(:final data) when kDebugMode) {
      debugPrint(
        '[$entityType] loaded request id=$id '
        'workflow=${data.metadata.workflowId} '
        'version=${data.workflowReference['version']} '
        'fields=${data.workflowReference.length}',
      );
    }
    return result;
  }

  @override
  Future<Result<List<WorkflowApprovalNode>>> approvalFlow(int requestId) =>
      requestResult(
        () async => [
          for (final row in requestObjects(
            await api.get('$endpoint/approval/happy/flow/$requestId'),
          ))
            _approvalNode(row),
        ],
      );

  static WorkflowApprovalNode _approvalNode(Map<String, dynamic> row) {
    final fields = {
      for (final entry in row.entries)
        entry.key.toLowerCase().replaceAll('_', ''): entry.value,
    };
    final id = int.tryParse('${fields['nodeid']}');
    if (id == null) throw const FormatException('Invalid approval node id.');
    return WorkflowApprovalNode(
      id: id,
      name: fields['nodename'] as String? ?? '',
      ownerName: fields['ownername'] as String?,
      ownerCount: int.tryParse('${fields['ownercount']}'),
      ownerType: fields['ownertype'] as String?,
      status: fields['status']?.toString(),
    );
  }

  @override
  Future<Result<PageResult<EmployeeIdentity>>> approvalOwners({
    required int nodeId,
    required int workflowId,
    required int page,
    required int size,
  }) => ApiWorkflowReferenceRepository(api)
      .owners(nodeId: nodeId, workflowId: workflowId, page: page, size: size);

  @override
  Future<Result<T>> create(D draft, {required WorkflowAction action}) =>
      _requests.create(draft, action: action);

  @override
  Future<Result<T>> update(int id, D draft, {required WorkflowAction action}) =>
      _requests.update(id, draft, action: action);

  @override
  Future<Result<void>> cancel(T request) => requestResult(() async {
    await api.put(
      '$endpoint/${request.metadata.id}',
      encodeCancellation(request),
    );
  });

  @override
  Future<Result<void>> execute(WorkflowCommand command) =>
      _requests.execute(command);

  @override
  Future<Result<List<WorkflowHistoryEntry>>> history(int workflowId) =>
      _requests.history(workflowId);

  @override
  Future<Result<List<WorkflowExecutor>>> executors(int workflowId) =>
      _requests.executors(workflowId);

  @override
  Future<Result<List<CustomFieldDefinition>>> customFields() =>
      ApiRequestCustomFieldRepository(api).fields(entityType);

  @override
  Future<Result<List<WorkflowOverrideExecutor>>> overrideExecutors(
    int employeeId,
  ) async {
    final result = await ApiWorkflowReferenceRepository(api)
        .overrideNodes(employeeId: employeeId, routeType: routeType);
    return switch (result) {
      Success(:final data) => Success([
        for (final node in data) WorkflowOverrideExecutor(node: node),
      ]),
      FailureResult(:final failure) => FailureResult(failure),
    };
  }

  @override
  Future<Result<int?>> applicantSendBackTarget(int workflowId) =>
      requestResult(() async {
        final targets = requestObjects(
          await api.get('$endpoint/send-back/$workflowId'),
        );
        int? applicantDetailId;
        var latestSequence = -1;
        for (final target in targets) {
          final node = target['node'];
          if (node is! Map || node['node_type'] != 'APPLICANT') continue;

          final id = requestInt(target, 'id');
          final sequence = (target['seq_number'] as int?) ?? -1;
          if (applicantDetailId == null ||
              sequence > latestSequence ||
              sequence == latestSequence && id > applicantDetailId) {
            applicantDetailId = id;
            latestSequence = sequence;
          }
        }
        return applicantDetailId;
      });

  @override
  Future<Result<T>> findByWorkflow(int workflowId) => requestResult(
    () async => decode(
      requestObject(
        await api.get('$endpoint/get', query: {'workflow': workflowId}),
      ),
    ),
  );
}
