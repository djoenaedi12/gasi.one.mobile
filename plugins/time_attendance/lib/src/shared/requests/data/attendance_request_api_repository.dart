import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../domain/attendance_employee_filter.dart';
import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';
import '../domain/attendance_request_query.dart';
import '../domain/attendance_request_repository.dart';
import 'attendance_request_model.dart';

class AttendanceRequestApiRepository<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft
>
    implements AttendanceRequestRepository<T, D> {
  AttendanceRequestApiRepository({
    required this.api,
    required this.endpoint,
    required this.entityType,
    required this.routeType,
    required this.decode,
    required Map<String, Object?> Function(D, WorkflowAction) encode,
    required this.encodeCancellation,
    required String periodFromQuery,
    required String periodToQuery,
  }) : _requests = ApiRequestRepository(
         api: api,
         endpoint: endpoint,
         decode: decode,
         encodeDraft: encode,
         listEndpoint: (query) => attendanceShowsApprovalHistory(query)
             ? '$endpoint/approval/history'
             : query.mode == RequestMode.approval
             ? '$endpoint/approval/pending'
             : endpoint,
         encodeQuery: (query) {
           final active = api.context.activeContext;
           if (active == null) throw StateError('No active business context.');
           final filters = Map<String, Object?>.from(query.filters)
             ..remove('statusFilter')
             ..remove('approvalStatusFilter')
             ..remove('periodFrom')
             ..remove('periodTo')
             ..remove('periodPreset')
             ..removeWhere(
               (key, _) => AttendanceEmployeeFilter.keys.contains(key),
             );
           final statuses = _apiStatuses(
             query.filters[attendanceStatusFilterKey(query.mode)],
           );
           final employees = AttendanceEmployeeFilter.read(query);
           return {
             ...filters,
             if (query.mode == RequestMode.approval)
               'executor': active.employee.id,
             if (query.search.trim().isNotEmpty)
               'requestNo.like': query.search.trim(),
             if (query.mode == RequestMode.submission && statuses.isNotEmpty)
               'workflowStatus.in': statuses,
             if (attendanceShowsApprovalHistory(query) && statuses.isNotEmpty)
               'executedWorkflowStatus': statuses,
             if (employees.isNotEmpty)
               if (query.mode == RequestMode.approval)
                 'employee.id': [for (final employee in employees) employee.id]
               else
                 'employee': employees.single.id,
             if (query.filters['periodFrom'] case final String value)
               periodFromQuery: value,
             if (query.filters['periodTo'] case final String value)
               periodToQuery: value,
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
  Future<Result<T>> find(int id) => _requests.find(id);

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
  Future<Result<List<AttendanceRequestExecutor>>> overrideExecutors(
    int employeeId,
  ) => requestResult(
    () async => [
      for (final row in requestObjects(
        await api.get(
          '/api/v1/workflow/node/getoverridenode',
          query: {'employee': employeeId, 'routeType': routeType},
        ),
      ))
        AttendanceRequestModel.decodeOverrideNode(row),
    ],
  );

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
