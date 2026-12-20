import 'package:gasione_core_api/gasione_core_api.dart';

import 'attendance_request.dart';

class AttendanceRequestDraft extends WorkflowRequestDraft {
  AttendanceRequestDraft({
    required super.employee,
    required this.dateFrom,
    required this.dateTo,
    required super.description,
    required super.assignment,
    required super.attachments,
    required super.customValues,
    required super.customValueIds,
    super.customFieldDefinitions,
    super.customValueVersions,
    required super.executors,
    super.assignee,
    super.legacyAttachment,
    super.requestId,
    super.requestNumber,
    super.workflowId,
    super.workflowReference,
    super.version,
    super.remark,
  });

  AttendanceRequestDraft.from(AttendanceRequestDraft draft)
    : this.fromWorkflow(draft, dateFrom: draft.dateFrom, dateTo: draft.dateTo);

  AttendanceRequestDraft.fromWorkflow(
    super.draft, {
    required this.dateFrom,
    required this.dateTo,
  }) : super.from();

  factory AttendanceRequestDraft.fromRequest(AttendanceRequest request) =>
      AttendanceRequestDraft.fromWorkflow(
        WorkflowRequestDraft.fromRequest(request),
        dateFrom: request.dateFrom,
        dateTo: request.dateTo,
      );

  final DateTime dateFrom;
  final DateTime dateTo;
}
