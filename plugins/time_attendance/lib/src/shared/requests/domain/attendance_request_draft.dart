import 'package:gasione_core_api/gasione_core_api.dart';

import 'attendance_request.dart';

class AttendanceRequestDraft {
  AttendanceRequestDraft({
    required this.employee,
    required this.dateFrom,
    required this.dateTo,
    required this.description,
    required this.assignment,
    required this.attachments,
    required Map<int, String?> customValues,
    required Map<int, int> customValueIds,
    required this.executors,
    this.assignee,
    this.legacyAttachment,
    this.requestId,
    this.requestNumber,
    this.workflowId,
    this.version,
    this.remark = '',
  }) : customValues = Map.unmodifiable(customValues),
       customValueIds = Map.unmodifiable(customValueIds);

  AttendanceRequestDraft.from(AttendanceRequestDraft draft)
    : this(
        employee: draft.employee,
        dateFrom: draft.dateFrom,
        dateTo: draft.dateTo,
        description: draft.description,
        assignment: draft.assignment,
        assignee: draft.assignee,
        attachments: draft.attachments,
        customValues: draft.customValues,
        customValueIds: draft.customValueIds,
        executors: draft.executors,
        legacyAttachment: draft.legacyAttachment,
        requestId: draft.requestId,
        requestNumber: draft.requestNumber,
        workflowId: draft.workflowId,
        version: draft.version,
        remark: draft.remark,
      );

  factory AttendanceRequestDraft.fromRequest(AttendanceRequest request) =>
      AttendanceRequestDraft(
        employee: request.metadata.employee,
        dateFrom: request.dateFrom,
        dateTo: request.dateTo,
        description: request.description,
        assignment: request.assignment,
        assignee: request.assignee,
        attachments: request.attachments,
        customValues: request.customValues,
        customValueIds: request.customValueIds,
        executors: request.executors,
        legacyAttachment: request.legacyAttachment,
        requestId: request.metadata.id,
        requestNumber: request.metadata.number,
        workflowId: request.metadata.workflowId,
        version: request.version,
      );

  final EmployeeIdentity employee;
  final DateTime dateFrom;
  final DateTime dateTo;
  final String description;
  final bool assignment;
  final EmployeeIdentity? assignee;
  final List<RequestAttachment> attachments;
  final Map<int, String?> customValues;
  final Map<int, int> customValueIds;
  final List<AttendanceRequestExecutor> executors;
  final String? legacyAttachment;
  final int? requestId;
  final String? requestNumber;
  final int? workflowId;
  final int? version;
  final String remark;
}
