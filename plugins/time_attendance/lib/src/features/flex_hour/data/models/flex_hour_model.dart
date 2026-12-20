import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart'
    show requestShiftSubtitle, WorkflowRequestModel;

import '../../../../shared/requests/data/attendance_request_model.dart';
import '../../domain/entities/flex_hour.dart';
import '../../domain/entities/flex_hour_draft.dart';

abstract final class FlexHourModel {
  static FlexHour decode(Map<String, dynamic> json) => FlexHour.fromCommon(
    AttendanceRequestModel.decode(
      json,
      fromKey: 'effective_date',
      toKey: 'expiry_date',
    ),
    shift: json['shift'] == null
        ? null
        : _shiftReference(Map<String, dynamic>.from(json['shift'] as Map)),
  );

  static RequestReference _shiftReference(Map<String, dynamic> json) =>
      WorkflowRequestModel.reference(
        json,
        subtitle: requestShiftSubtitle(json),
      );

  static Map<String, Object?> encode(
    FlexHourDraft draft,
    WorkflowAction action,
  ) => _encodeDraft(draft, WorkflowRequestModel.statusFor(action));

  static Map<String, Object?> encodeCancellation(FlexHour request) =>
      _encodeDraft(
        FlexHourDraft.fromRequest(request),
        WorkflowStatus.cancelled,
      );

  static Map<String, Object?> _encodeDraft(
    FlexHourDraft draft,
    WorkflowStatus status,
  ) => {
    ...AttendanceRequestModel.encodeDraft(
      draft,
      status,
      entityType: 'FlexHour',
      fromKey: 'effective_date',
      toKey: 'expiry_date',
    ),
    'shift': switch (draft.shift) {
      final shift? => {
        'id': shift.id,
        'name': shift.label,
        if (shift.version != null) 'version': shift.version,
      },
      null => null,
    },
  };
}
