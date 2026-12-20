import 'package:flutter/foundation.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';

/// Attendance features add their date range to the common workflow draft.
abstract class AttendanceFormCubit<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft,
  V extends Object
>
    extends RequestFormCubit<T, D, V> {
  AttendanceFormCubit({
    required super.repository,
    required super.contextProvider,
    required super.entityType,
    required super.initialValues,
    super.request,
  });

  @protected
  AttendanceRequestDraft buildAttendanceDraft({
    required DateTime dateFrom,
    required DateTime dateTo,
    required String description,
  }) => AttendanceRequestDraft.fromWorkflow(
    buildCommonDraft(description: description),
    dateFrom: dateFrom,
    dateTo: dateTo,
  );
}
