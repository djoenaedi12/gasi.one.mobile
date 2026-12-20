import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';

abstract final class AttendanceRequestModel {
  static AttendanceRequest decode(
    Map<String, dynamic> json, {
    required String fromKey,
    String? toKey,
  }) => AttendanceRequest.fromWorkflow(
    WorkflowRequestModel.decode(json),
    dateFrom: DateTime.parse(requestString(json, fromKey)),
    dateTo: DateTime.parse(requestString(json, toKey ?? fromKey)),
  );

  static Map<String, Object?> encodeDraft(
    AttendanceRequestDraft draft,
    WorkflowStatus status, {
    required String entityType,
    required String fromKey,
    String? toKey,
  }) => {
    ...WorkflowRequestModel.encodeDraft(draft, status, entityType: entityType),
    fromKey: date(draft.dateFrom),
    ?toKey: date(draft.dateTo),
  };

  static String date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
