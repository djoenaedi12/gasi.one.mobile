import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../shared/requests/domain/attendance_request_draft.dart';
import 'flex_hour.dart';

final class FlexHourDraft extends AttendanceRequestDraft {
  FlexHourDraft({
    required super.employee,
    required super.dateFrom,
    required super.dateTo,
    required this.shift,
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

  FlexHourDraft.fromCommon(super.draft, {required this.shift}) : super.from();

  factory FlexHourDraft.fromRequest(FlexHour request) =>
      FlexHourDraft.fromCommon(
        AttendanceRequestDraft.fromRequest(request),
        shift: request.shift,
      );

  final RequestReference? shift;
}
