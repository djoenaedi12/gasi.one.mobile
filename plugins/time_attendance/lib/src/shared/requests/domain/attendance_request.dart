import 'package:gasione_core_api/gasione_core_api.dart';

class AttendanceRequest extends WorkflowRequest {
  AttendanceRequest({
    required super.metadata,
    required this.dateFrom,
    required this.dateTo,
    required super.description,
    required super.assignment,
    required super.attachments,
    required super.customValues,
    required super.customValueIds,
    super.customFieldDefinitions,
    super.customValueVersions,
    super.customFieldLabels,
    required super.executors,
    required super.pendingApprovers,
    super.workflowDetails,
    super.workflowReference,
    super.requiredRemarks,
    super.version,
    super.assignee,
    super.legacyAttachment,
    super.sentBackToApplicant,
  });

  AttendanceRequest.from(AttendanceRequest request)
    : this.fromWorkflow(
        request,
        dateFrom: request.dateFrom,
        dateTo: request.dateTo,
      );

  AttendanceRequest.fromWorkflow(
    super.request, {
    required this.dateFrom,
    required this.dateTo,
  }) : super.from();

  final DateTime dateFrom;
  final DateTime dateTo;
}
