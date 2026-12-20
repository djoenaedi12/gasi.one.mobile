import '../context/active_business_context.dart';
import 'request_contracts.dart';

final class WorkflowOverrideExecutor {
  const WorkflowOverrideExecutor({
    required this.node,
    this.id,
    this.version,
    this.employee,
  });

  final WorkflowNode node;
  final int? id;
  final int? version;
  final EmployeeIdentity? employee;

  int get nodeId => node.id;
  String get nodeName => node.name;

  WorkflowOverrideExecutor copyWith({
    EmployeeIdentity? employee,
    int? id,
    int? version,
  }) => WorkflowOverrideExecutor(
    node: node,
    id: id ?? this.id,
    version: version ?? this.version,
    employee: employee,
  );
}

class WorkflowRequest {
  WorkflowRequest({
    required this.metadata,
    required this.description,
    required this.assignment,
    required this.attachments,
    required Map<int, String?> customValues,
    required Map<int, int> customValueIds,
    Map<int, String> customFieldLabels = const {},
    Map<int, CustomFieldDefinition> customFieldDefinitions = const {},
    Map<int, int> customValueVersions = const {},
    required this.executors,
    required List<EmployeeIdentity> pendingApprovers,
    List<WorkflowHistoryEntry> workflowDetails = const [],
    Map<String, Object?> workflowReference = const {},
    Set<WorkflowStatus> requiredRemarks = const {},
    this.version,
    this.assignee,
    this.legacyAttachment,
    this.sentBackToApplicant = false,
  }) : customValues = Map.unmodifiable(customValues),
       customValueIds = Map.unmodifiable(customValueIds),
       customFieldLabels = Map.unmodifiable(customFieldLabels),
       customFieldDefinitions = Map.unmodifiable(customFieldDefinitions),
       customValueVersions = Map.unmodifiable(customValueVersions),
       pendingApprovers = List.unmodifiable(pendingApprovers),
       workflowDetails = List.unmodifiable(workflowDetails),
       workflowReference = Map.unmodifiable(workflowReference),
       requiredRemarks = Set.unmodifiable(requiredRemarks);

  WorkflowRequest.from(WorkflowRequest request)
    : this(
        metadata: request.metadata,
        description: request.description,
        assignment: request.assignment,
        attachments: request.attachments,
        customValues: request.customValues,
        customValueIds: request.customValueIds,
        customFieldLabels: request.customFieldLabels,
        customFieldDefinitions: request.customFieldDefinitions,
        customValueVersions: request.customValueVersions,
        executors: request.executors,
        pendingApprovers: request.pendingApprovers,
        workflowDetails: request.workflowDetails,
        workflowReference: request.workflowReference,
        requiredRemarks: request.requiredRemarks,
        version: request.version,
        assignee: request.assignee,
        legacyAttachment: request.legacyAttachment,
        sentBackToApplicant: request.sentBackToApplicant,
      );

  final RequestMetadata metadata;
  final String description;
  final bool assignment;
  final EmployeeIdentity? assignee;
  final List<RequestAttachment> attachments;
  final Map<int, String?> customValues;
  final Map<int, int> customValueIds;
  final Map<int, String> customFieldLabels;
  final Map<int, CustomFieldDefinition> customFieldDefinitions;
  final Map<int, int> customValueVersions;
  final List<WorkflowOverrideExecutor> executors;
  final List<EmployeeIdentity> pendingApprovers;
  final List<WorkflowHistoryEntry> workflowDetails;

  /// Original workflow entity metadata, including its persistence version.
  final Map<String, Object?> workflowReference;
  final Set<WorkflowStatus> requiredRemarks;
  final int? version;
  final String? legacyAttachment;
  final bool sentBackToApplicant;

  List<RequestAttachmentRequirement> get attachmentRequirements => const [];

  bool requiresRemark(WorkflowAction action) =>
      requiredRemarks.contains(switch (action) {
        WorkflowAction.reject => WorkflowStatus.rejected,
        WorkflowAction.sendBack => WorkflowStatus.sentBack,
        WorkflowAction.pullBack => WorkflowStatus.pulledBack,
        WorkflowAction.revoke ||
        WorkflowAction.revokeApproval => WorkflowStatus.revoked,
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
