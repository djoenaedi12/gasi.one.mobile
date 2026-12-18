import '../../../../shared/requests/domain/attendance_request.dart';
import 'attendance_correction_type.dart';

final class AttendanceCorrection extends AttendanceRequest {
  AttendanceCorrection.fromCommon(
    super.request, {
    required this.type,
    required this.checkIn,
    required this.checkOut,
  }) : super.from();

  DateTime get attendanceDate => dateFrom;
  final AttendanceCorrectionType type;
  final DateTime? checkIn;
  final DateTime? checkOut;
}
