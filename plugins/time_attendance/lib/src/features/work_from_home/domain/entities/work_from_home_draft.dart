import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../shared/requests/domain/attendance_request_draft.dart';
import 'work_from_home.dart';

final class WorkFromHomeDraft extends AttendanceRequestDraft {
  WorkFromHomeDraft({
    required super.employee,
    required super.dateFrom,
    required super.dateTo,
    required this.duration,
    required this.location,
    required super.description,
    required super.assignment,
    required super.attachments,
    required super.customValues,
    required super.customValueIds,
    super.customFieldDefinitions,
    super.customValueVersions,
    required super.executors,
    this.workingLocation,
    super.assignee,
    super.legacyAttachment,
    super.requestId,
    super.requestNumber,
    super.workflowId,
    super.workflowReference,
    super.version,
    super.remark,
  });

  WorkFromHomeDraft.fromCommon(
    super.draft, {
    required this.duration,
    required this.location,
    this.workingLocation,
  }) : super.from();

  factory WorkFromHomeDraft.fromRequest(WorkFromHome request) =>
      WorkFromHomeDraft.fromCommon(
        AttendanceRequestDraft.fromRequest(request),
        duration: request.duration,
        workingLocation: request.workingLocation,
        location: request.location,
      );

  final double duration;
  final RequestReference? workingLocation;
  final String location;
}
