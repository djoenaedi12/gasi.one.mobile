import '../../../../shared/requests/domain/attendance_request_repository.dart';
import '../entities/flex_hour.dart';
import '../entities/flex_hour_draft.dart';

abstract interface class FlexHourRepository
    implements AttendanceRequestRepository<FlexHour, FlexHourDraft> {}
