import '../../../../shared/requests/domain/attendance_request_draft.dart';
import 'attendance_correction.dart';
import 'attendance_correction_type.dart';

final class AttendanceCorrectionDraft extends AttendanceRequestDraft {
  AttendanceCorrectionDraft({
    required super.employee,
    required DateTime attendanceDate,
    required this.type,
    required this.checkIn,
    required this.checkOut,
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
  }) : super(dateFrom: attendanceDate, dateTo: attendanceDate);

  AttendanceCorrectionDraft.fromCommon(
    super.draft, {
    required this.type,
    required this.checkIn,
    required this.checkOut,
  }) : super.from();

  factory AttendanceCorrectionDraft.fromRequest(AttendanceCorrection request) =>
      AttendanceCorrectionDraft.fromCommon(
        AttendanceRequestDraft.fromRequest(request),
        type: request.type,
        checkIn: request.checkIn,
        checkOut: request.checkOut,
      );

  final AttendanceCorrectionType type;
  final DateTime? checkIn;
  final DateTime? checkOut;
}
