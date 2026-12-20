import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../shared/requests/domain/attendance_request.dart';

final class WorkFromHome extends AttendanceRequest {
  WorkFromHome({
    required super.metadata,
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
    super.customFieldLabels,
    required super.executors,
    required super.pendingApprovers,
    super.workflowDetails,
    super.workflowReference,
    super.requiredRemarks,
    super.version,
    this.workingLocation,
    super.assignee,
    super.legacyAttachment,
    super.sentBackToApplicant,
  });

  WorkFromHome.fromCommon(
    super.request, {
    required this.duration,
    required this.location,
    this.workingLocation,
  }) : super.from();

  final double duration;
  final RequestReference? workingLocation;
  final String location;
}
