import '../context/active_business_context.dart';
import '../errors/failure.dart';
import '../pagination/page_result.dart';
import '../result/result.dart';

enum RequestMode { submission, approval }

enum WorkflowStatus {
  drafted('DRAFTED'),
  submitted('SUBMITTED'),
  approved('APPROVED'),
  rejected('REJECTED'),
  revoked('REVOKED'),
  cancelled('CANCELLED'),
  approvalProcess('APPROVAL_PROCESS'),
  sentBack('SENDBACKED'),
  pulledBack('PULLBACKED');

  const WorkflowStatus(this.wireValue);
  final String wireValue;
  static WorkflowStatus parse(String value) => values.firstWhere(
    (s) => s.wireValue == value,
    orElse: () => throw const FormatException('Invalid workflow status.'),
  );
}

enum WorkflowAction {
  draft,
  submit,
  approve,
  reject,
  sendBack,
  pullBack,
  revoke,
  revokeApproval,
}

final class WorkflowHistoryEntry {
  const WorkflowHistoryEntry({
    required this.id,
    required this.status,
    this.nodeId,
    this.nodeName,
    this.executor,
    this.executedAt,
    this.remark,
  });
  final int id;
  final int? nodeId;
  final String? nodeName;
  final WorkflowStatus? status;
  final EmployeeIdentity? executor;
  final DateTime? executedAt;
  final String? remark;
}

final class WorkflowApprovalNode {
  const WorkflowApprovalNode({
    required this.id,
    required this.name,
    this.ownerName,
    this.ownerCount,
    this.ownerType,
    this.status,
  });

  final int id;
  final String name;
  final String? ownerName;
  final int? ownerCount;
  final String? ownerType;
  final String? status;
}

final class WorkflowExecutor {
  const WorkflowExecutor({this.nodeId, required this.employee});
  final int? nodeId;
  final EmployeeIdentity employee;
}

final class RequestAttachment {
  const RequestAttachment({
    required this.id,
    required this.name,
    required this.contentType,
    required this.size,
    this.metadata,
    this.property = const {},
    this.referenceData = const {},
  });
  final int id;
  final String name;
  final String contentType;
  final int size;
  final RequestAttachmentMetadata? metadata;

  /// Media properties supplied by the API, including document classification.
  final Map<String, Object?> property;

  /// Original media entity from upload or detail, including its version.
  final Map<String, Object?> referenceData;

  String? get documentType {
    for (final key in ['documentType', 'attachmentDocument']) {
      if (property[key] case final String value when value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}

final class RequestAttachmentRequirement {
  const RequestAttachmentRequirement({
    required this.document,
    this.mandatory = false,
  });

  final String document;
  final bool mandatory;

  bool matches(RequestAttachment attachment) =>
      attachment.documentType?.toLowerCase() == document.trim().toLowerCase();

  int uploadedCount(Iterable<RequestAttachment> attachments) =>
      attachments.where(matches).length;

  static List<RequestAttachmentRequirement> missingRequired(
    Iterable<RequestAttachmentRequirement> requirements,
    Iterable<RequestAttachment> attachments,
  ) => [
    for (final requirement in requirements)
      if (requirement.mandatory && !attachments.any(requirement.matches))
        requirement,
  ];
}

final class RequestAttachmentMetadata {
  const RequestAttachmentMetadata({
    this.latitude,
    this.longitude,
    this.address,
    this.createdAt,
  });

  final String? latitude;
  final String? longitude;
  final String? address;
  final DateTime? createdAt;
}

final class CustomFieldOption {
  const CustomFieldOption(this.value, this.label);
  final String value;
  final String label;
}

final class CustomFieldDefinition {
  const CustomFieldDefinition({
    required this.id,
    required this.name,
    required this.type,
    required this.required,
    required this.editable,
    this.description,
    this.defaultValue,
    this.minLength,
    this.maxLength,
    this.options = const [],
    this.referenceData = const {},
  });
  final int id;
  final String name;
  final String type;
  final bool required;
  final bool editable;
  final String? description;
  final String? defaultValue;
  final int? minLength;
  final int? maxLength;
  final List<CustomFieldOption> options;

  /// Original field metadata required when submitting a custom value.
  final Map<String, Object?> referenceData;
}

final class CustomFieldValue {
  const CustomFieldValue(this.fieldId, this.value);
  final int fieldId;
  final Object? value;
}

final class RequestMetadata {
  const RequestMetadata({
    required this.id,
    required this.number,
    required this.status,
    required this.employee,
    this.workflowId,
    this.workflowNodeEditable = false,
    this.createdAt,
  });
  final int id;
  final String number;
  final WorkflowStatus status;
  final EmployeeIdentity employee;
  final int? workflowId;

  /// Editability configured on the request's current workflow node.
  final bool workflowNodeEditable;

  final DateTime? createdAt;
}

final class RequestQuery {
  RequestQuery({
    this.mode = RequestMode.submission,
    this.search = '',
    Map<String, Object?> filters = const {},
    List<String> sort = const [],
    this.page = 0,
    this.size = 10,
  }) : filters = Map.unmodifiable(filters),
       sort = List.unmodifiable(sort);
  final RequestMode mode;
  final String search;

  /// Feature-owned mapping to the installed API's query names.
  final Map<String, Object?> filters;
  final List<String> sort;
  final int page;
  final int size;
  RequestQuery copyWith({
    String? search,
    Map<String, Object?>? filters,
    List<String>? sort,
    int? page,
  }) => RequestQuery(
    mode: mode,
    search: search ?? this.search,
    filters: filters ?? this.filters,
    sort: sort ?? this.sort,
    page: page ?? this.page,
    size: size,
  );
}

final class WorkflowCommand {
  const WorkflowCommand({
    required this.action,
    required this.workflowId,
    this.workflowReference = const {},
    this.remark = '',
    this.sendBackDetailId,
    this.employeeId,
  });
  final WorkflowAction action;
  final int workflowId;
  final Map<String, Object?> workflowReference;
  final String remark;
  final int? sendBackDetailId;
  final int? employeeId;
}

abstract interface class RequestRepository<T, D> {
  Future<Result<PageResult<T>>> list(RequestQuery query);
  Future<Result<T>> find(int id);
  Future<Result<T>> create(D draft, {required WorkflowAction action});
  Future<Result<T>> update(int id, D draft, {required WorkflowAction action});
  Future<Result<void>> execute(WorkflowCommand command);
  Future<Result<List<WorkflowHistoryEntry>>> history(int workflowId);
  Future<Result<List<WorkflowExecutor>>> executors(int workflowId);
}

final class BulkActionResult {
  BulkActionResult({
    required Set<int> succeeded,
    required Map<int, Failure> failures,
  }) : succeeded = Set.unmodifiable(succeeded),
       failures = Map.unmodifiable(failures);
  final Set<int> succeeded;
  final Map<int, Failure> failures;
}

abstract interface class AttachmentRepository {
  Future<Result<RequestAttachment>> upload({
    required String path,
    required String name,
    required String contentType,
    String? documentType,
    Map<String, String> parameters = const {},
  });
  Future<Result<List<int>>> download(String name);
}

abstract interface class CustomFieldRepository {
  Future<Result<List<CustomFieldDefinition>>> fields(String entityType);
}

final class WorkflowNode {
  WorkflowNode({
    required this.id,
    required this.name,
    required this.editable,
    required this.ownerType,
    required List<int> ownerIds,
    this.version,
  }) : ownerIds = List.unmodifiable(ownerIds);
  final int id;
  final String name;
  final bool editable;
  final String? ownerType;
  final List<int> ownerIds;
  final int? version;

  Map<String, Object?> get overrideEmployeeFilters {
    final key = switch (ownerType) {
      'EMPLOYEE' => 'id',
      'ATTRIBUTE' => 'attribute',
      'ATTRIBUTE_ORGANIZATION_OF_APPLICANT' => 'attributeDept',
      _ => null,
    };
    return {'recordRule': 0, 'active': '1', 'sort': 'name,ASC', ?key: ownerIds};
  }
}

abstract interface class WorkflowReferenceRepository {
  Future<Result<PageResult<EmployeeIdentity>>> owners({
    required int nodeId,
    required int workflowId,
    required int page,
    required int size,
  });

  Future<Result<List<WorkflowNode>>> overrideNodes({
    required int employeeId,
    required String routeType,
  });
  Future<Result<List<WorkflowHistoryEntry>>> sendBackTargets(int workflowId);
}
