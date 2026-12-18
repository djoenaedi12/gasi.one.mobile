import 'package:gasione_core_api/gasione_core_api.dart';

final class AttendanceRequestExecutor {
  const AttendanceRequestExecutor({
    required this.nodeId,
    required this.nodeName,
    required this.editable,
    this.employee,
  });

  final int nodeId;
  final String nodeName;
  final bool editable;
  final EmployeeIdentity? employee;

  AttendanceRequestExecutor copyWith({EmployeeIdentity? employee}) =>
      AttendanceRequestExecutor(
        nodeId: nodeId,
        nodeName: nodeName,
        editable: editable,
        employee: employee,
      );
}

class AttendanceRequest {
  AttendanceRequest({
    required this.metadata,
    required this.dateFrom,
    required this.dateTo,
    required this.description,
    required this.assignment,
    required this.attachments,
    required Map<int, String?> customValues,
    required Map<int, int> customValueIds,
    Map<int, String> customFieldLabels = const {},
    required this.executors,
    required List<EmployeeIdentity> pendingApprovers,
    List<WorkflowHistoryEntry> workflowDetails = const [],
    Set<WorkflowStatus> requiredRemarks = const {},
    this.version,
    this.assignee,
    this.legacyAttachment,
    this.sentBackToApplicant = false,
  }) : customValues = Map.unmodifiable(customValues),
       customValueIds = Map.unmodifiable(customValueIds),
       customFieldLabels = Map.unmodifiable(customFieldLabels),
       pendingApprovers = List.unmodifiable(pendingApprovers),
       workflowDetails = List.unmodifiable(workflowDetails),
       requiredRemarks = Set.unmodifiable(requiredRemarks);

  AttendanceRequest.from(AttendanceRequest request)
    : this(
        metadata: request.metadata,
        dateFrom: request.dateFrom,
        dateTo: request.dateTo,
        description: request.description,
        assignment: request.assignment,
        attachments: request.attachments,
        customValues: request.customValues,
        customValueIds: request.customValueIds,
        customFieldLabels: request.customFieldLabels,
        executors: request.executors,
        pendingApprovers: request.pendingApprovers,
        workflowDetails: request.workflowDetails,
        requiredRemarks: request.requiredRemarks,
        version: request.version,
        assignee: request.assignee,
        legacyAttachment: request.legacyAttachment,
        sentBackToApplicant: request.sentBackToApplicant,
      );

  final RequestMetadata metadata;
  final DateTime dateFrom;
  final DateTime dateTo;
  final String description;
  final bool assignment;
  final EmployeeIdentity? assignee;
  final List<RequestAttachment> attachments;
  final Map<int, String?> customValues;
  final Map<int, int> customValueIds;
  final Map<int, String> customFieldLabels;
  final List<AttendanceRequestExecutor> executors;
  final List<EmployeeIdentity> pendingApprovers;
  final List<WorkflowHistoryEntry> workflowDetails;
  final Set<WorkflowStatus> requiredRemarks;
  final int? version;
  final String? legacyAttachment;
  final bool sentBackToApplicant;

  bool requiresRemark(WorkflowAction action) =>
      requiredRemarks.contains(switch (action) {
        WorkflowAction.reject => WorkflowStatus.rejected,
        WorkflowAction.sendBack => WorkflowStatus.sentBack,
        WorkflowAction.pullBack => WorkflowStatus.pulledBack,
        WorkflowAction.revoke => WorkflowStatus.revoked,
        _ => null,
      });

  bool get canCancel =>
      metadata.status == WorkflowStatus.drafted ||
      metadata.status == WorkflowStatus.pulledBack;

  bool get canEdit =>
      canCancel ||
      (metadata.status == WorkflowStatus.sentBack && sentBackToApplicant);

  bool get canPullBack => switch (metadata.status) {
    WorkflowStatus.submitted || WorkflowStatus.approvalProcess => true,
    WorkflowStatus.sentBack => !sentBackToApplicant,
    _ => false,
  };

  bool get canRevoke => metadata.status == WorkflowStatus.approved;
  bool get isPendingApproval => const {
    WorkflowStatus.submitted,
    WorkflowStatus.approvalProcess,
    WorkflowStatus.sentBack,
  }.contains(metadata.status);
}
