import 'package:gasione_core_api/gasione_core_api.dart';

import '../entities/attendance_correction.dart';
import '../entities/attendance_correction_draft.dart';

abstract interface class AttendanceCorrectionRepository
    implements
        WorkflowRequestRepository<
          AttendanceCorrection,
          AttendanceCorrectionDraft
        > {}
