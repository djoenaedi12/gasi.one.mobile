import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart'
    show WorkflowRequestModel;

import '../../../../shared/requests/data/attendance_request_model.dart';
import '../../domain/entities/work_from_home.dart';
import '../../domain/entities/work_from_home_draft.dart';

abstract final class WorkFromHomeModel {
  static WorkFromHome decode(Map<String, dynamic> json) =>
      WorkFromHome.fromCommon(
        AttendanceRequestModel.decode(
          json,
          fromKey: 'date_from',
          toKey: 'date_to',
        ),
        duration: (json['duration'] as num?)?.toDouble() ?? 0,
        workingLocation: json['working_location'] == null
            ? null
            : WorkflowRequestModel.reference(
                Map<String, dynamic>.from(json['working_location'] as Map),
              ),
        location: json['location_str'] as String? ?? '',
      );

  static Map<String, Object?> encode(
    WorkFromHomeDraft draft,
    WorkflowAction action,
  ) => _encodeDraft(draft, WorkflowRequestModel.statusFor(action));

  static Map<String, Object?> encodeCancellation(WorkFromHome request) =>
      _encodeDraft(
        WorkFromHomeDraft.fromRequest(request),
        WorkflowStatus.cancelled,
      );

  static Map<String, Object?> _encodeDraft(
    WorkFromHomeDraft draft,
    WorkflowStatus status,
  ) => {
    ...AttendanceRequestModel.encodeDraft(
      draft,
      status,
      entityType: 'WorkFromHome',
      fromKey: 'date_from',
      toKey: 'date_to',
    ),
    'duration': draft.duration,
    'working_location': switch (draft.workingLocation) {
      final location? => {
        'id': location.id,
        'name': location.label,
        if (location.version != null) 'version': location.version,
      },
      null => null,
    },
    'location': '',
    'location_str': draft.location,
  };
}
