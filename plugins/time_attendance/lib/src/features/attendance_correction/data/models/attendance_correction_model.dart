import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart'
    show WorkflowRequestModel;

import '../../../../shared/requests/data/attendance_request_model.dart';
import '../../domain/entities/attendance_correction.dart';
import '../../domain/entities/attendance_correction_draft.dart';
import '../../domain/entities/attendance_correction_type.dart';

abstract final class AttendanceCorrectionModel {
  static AttendanceCorrection decode(Map<String, dynamic> json) =>
      AttendanceCorrection.fromCommon(
        AttendanceRequestModel.decode(json, fromKey: 'attendance_date'),
        type: _decodeType(json['correction_type']),
        checkIn: _time(json['check_in']),
        checkOut: _time(json['check_out']),
      );

  static Map<String, Object?> encode(
    AttendanceCorrectionDraft draft,
    WorkflowAction action,
  ) => _encodeDraft(draft, WorkflowRequestModel.statusFor(action));

  static Map<String, Object?> encodeCancellation(
    AttendanceCorrection request,
  ) => _encodeDraft(
    AttendanceCorrectionDraft.fromRequest(request),
    WorkflowStatus.cancelled,
  );

  static Map<String, Object?> _encodeDraft(
    AttendanceCorrectionDraft draft,
    WorkflowStatus status,
  ) => {
    ...AttendanceRequestModel.encodeDraft(
      draft,
      status,
      entityType: 'AttendanceCorrection',
      fromKey: 'attendance_date',
    ),
    'correction_type': draft.type.wireValue,
    'check_in': draft.type.includesCheckIn ? _wireTime(draft.checkIn) : null,
    'check_out': draft.type.includesCheckOut ? _wireTime(draft.checkOut) : null,
  };

  static AttendanceCorrectionType _decodeType(Object? value) {
    // Records created before correction_type was added corrected both times.
    if (value == null || value == '') return AttendanceCorrectionType.both;
    return AttendanceCorrectionType.values.firstWhere(
      (type) => type.wireValue == value,
      orElse: () => throw const FormatException('Invalid correction type.'),
    );
  }

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static String? _wireTime(DateTime? value) {
    if (value == null) return null;
    final time = [
      value.hour,
      value.minute,
      value.second,
    ].map((part) => part.toString().padLeft(2, '0')).join(':');
    return '${AttendanceRequestModel.date(value)} $time';
  }
}
