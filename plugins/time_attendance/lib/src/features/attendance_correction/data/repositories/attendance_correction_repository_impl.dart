import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../../shared/requests/data/attendance_request_api_repository.dart';
import '../../domain/entities/attendance_correction.dart';
import '../../domain/entities/attendance_correction_draft.dart';
import '../../domain/entities/attendance_correction_type_filter.dart';
import '../../domain/repositories/attendance_correction_repository.dart';
import '../models/attendance_correction_model.dart';

final class AttendanceCorrectionRepositoryImpl
    extends
        AttendanceRequestApiRepository<
          AttendanceCorrection,
          AttendanceCorrectionDraft
        >
    implements AttendanceCorrectionRepository {
  AttendanceCorrectionRepositoryImpl(RequestApi api)
    : super(
        api: api,
        endpoint: '/api/v1/attendance/correction',
        entityType: 'AttendanceCorrection',
        routeType: 'ATTENDANCE_CORRECTION',
        decode: AttendanceCorrectionModel.decode,
        encode: AttendanceCorrectionModel.encode,
        encodeCancellation: AttendanceCorrectionModel.encodeCancellation,
        periodFromQuery: 'attendanceDate.gte',
        periodToQuery: 'attendanceDate.lte',
      );

  @override
  Future<Result<PageResult<AttendanceCorrection>>> list(RequestQuery query) {
    final types = AttendanceCorrectionTypeFilter.read(query);
    final filters = Map<String, Object?>.of(query.filters)
      ..remove(AttendanceCorrectionTypeFilter.selectionKey);
    if (types.isNotEmpty) filters['correctionType.in'] = types.toList();
    return super.list(query.copyWith(filters: filters));
  }
}
