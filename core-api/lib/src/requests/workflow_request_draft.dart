import '../context/active_business_context.dart';
import 'request_contracts.dart';
import 'workflow_request.dart';

class WorkflowRequestDraft {
  WorkflowRequestDraft({
    required this.employee,
    required this.description,
    required this.assignment,
    required this.attachments,
    required Map<int, String?> customValues,
    required Map<int, int> customValueIds,
    Map<int, CustomFieldDefinition> customFieldDefinitions = const {},
    Map<int, int> customValueVersions = const {},
    required this.executors,
    this.assignee,
    this.legacyAttachment,
    this.requestId,
    this.requestNumber,
    this.workflowId,
    Map<String, Object?> workflowReference = const {},
    this.version,
    this.remark = '',
  }) : customValues = Map.unmodifiable(customValues),
       customValueIds = Map.unmodifiable(customValueIds),
       customFieldDefinitions = Map.unmodifiable(customFieldDefinitions),
       customValueVersions = Map.unmodifiable(customValueVersions),
       workflowReference = Map.unmodifiable(workflowReference);

  WorkflowRequestDraft.from(WorkflowRequestDraft draft)
    : this(
        employee: draft.employee,
        description: draft.description,
        assignment: draft.assignment,
        assignee: draft.assignee,
        attachments: draft.attachments,
        customValues: draft.customValues,
        customValueIds: draft.customValueIds,
        customFieldDefinitions: draft.customFieldDefinitions,
        customValueVersions: draft.customValueVersions,
        executors: draft.executors,
        legacyAttachment: draft.legacyAttachment,
        requestId: draft.requestId,
        requestNumber: draft.requestNumber,
        workflowId: draft.workflowId,
        workflowReference: draft.workflowReference,
        version: draft.version,
        remark: draft.remark,
      );

  factory WorkflowRequestDraft.fromRequest(WorkflowRequest request) =>
      WorkflowRequestDraft(
        employee: request.metadata.employee,
        description: request.description,
        assignment: request.assignment,
        assignee: request.assignee,
        attachments: request.attachments,
        customValues: request.customValues,
        customValueIds: request.customValueIds,
        customFieldDefinitions: request.customFieldDefinitions,
        customValueVersions: request.customValueVersions,
        executors: request.executors,
        legacyAttachment: request.legacyAttachment,
        requestId: request.metadata.id,
        requestNumber: request.metadata.number,
        workflowId: request.metadata.workflowId,
        workflowReference: request.workflowReference,
        version: request.version,
      );

  final EmployeeIdentity employee;
  final String description;
  final bool assignment;
  final EmployeeIdentity? assignee;
  final List<RequestAttachment> attachments;
  final Map<int, String?> customValues;
  final Map<int, int> customValueIds;
  final Map<int, CustomFieldDefinition> customFieldDefinitions;
  final Map<int, int> customValueVersions;
  final List<WorkflowOverrideExecutor> executors;
  final String? legacyAttachment;
  final int? requestId;
  final String? requestNumber;
  final int? workflowId;
  final Map<String, Object?> workflowReference;
  final int? version;
  final String remark;
}
