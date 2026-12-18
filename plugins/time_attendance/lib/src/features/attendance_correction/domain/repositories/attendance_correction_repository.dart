import '../../../../shared/requests/domain/attendance_request_repository.dart';
import '../entities/attendance_correction.dart';
import '../entities/attendance_correction_draft.dart';

abstract interface class AttendanceCorrectionRepository
    implements
        AttendanceRequestRepository<
          AttendanceCorrection,
          AttendanceCorrectionDraft
        > {}
