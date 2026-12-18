import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../../shared/requests/data/attendance_request_api_repository.dart';
import '../../domain/entities/flex_hour.dart';
import '../../domain/entities/flex_hour_draft.dart';
import '../../domain/entities/flex_hour_shift_filter.dart';
import '../../domain/repositories/flex_hour_repository.dart';
import '../models/flex_hour_model.dart';

final class FlexHourRepositoryImpl
    extends AttendanceRequestApiRepository<FlexHour, FlexHourDraft>
    implements FlexHourRepository {
  FlexHourRepositoryImpl(RequestApi api)
    : super(
        api: api,
        endpoint: '/api/v1/attendance/flex-hour',
        entityType: 'FlexHour',
        routeType: 'FLEX_HOUR',
        decode: FlexHourModel.decode,
        encode: FlexHourModel.encode,
        encodeCancellation: FlexHourModel.encodeCancellation,
        periodFromQuery: 'effectiveDate.gte',
        periodToQuery: 'expiryDate.lte',
      );

  @override
  Future<Result<PageResult<FlexHour>>> list(RequestQuery query) {
    final shifts = FlexHourShiftFilter.read(query);
    final filters = Map<String, Object?>.of(query.filters)
      ..remove(FlexHourShiftFilter.selectionKey);
    if (shifts.isNotEmpty) {
      filters['shift.id'] = [for (final shift in shifts) shift.id];
    }
    return super.list(query.copyWith(filters: filters));
  }
}
