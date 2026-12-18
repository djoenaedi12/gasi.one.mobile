import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../../shared/requests/data/attendance_request_api_repository.dart';
import '../../../../shared/requests/data/attendance_request_model.dart';
import '../../domain/entities/work_from_home.dart';
import '../../domain/entities/work_from_home_draft.dart';
import '../../domain/entities/work_from_home_location_filter.dart';
import '../../domain/repositories/work_from_home_repository.dart';
import '../models/work_from_home_model.dart';

final class WorkFromHomeRepositoryImpl
    extends AttendanceRequestApiRepository<WorkFromHome, WorkFromHomeDraft>
    implements WorkFromHomeRepository {
  WorkFromHomeRepositoryImpl(RequestApi api)
    : super(
        api: api,
        endpoint: _endpoint,
        entityType: 'WorkFromHome',
        routeType: 'WORK_FROM_HOME',
        decode: WorkFromHomeModel.decode,
        encode: WorkFromHomeModel.encode,
        encodeCancellation: WorkFromHomeModel.encodeCancellation,
        periodFromQuery: 'dateFrom.gte',
        periodToQuery: 'dateTo.lte',
      );

  static const _endpoint = '/api/v1/attendance/wfh';

  @override
  Future<Result<PageResult<WorkFromHome>>> list(RequestQuery query) {
    final locations = WorkFromHomeLocationFilter.read(query);
    final filters = Map<String, Object?>.of(query.filters)
      ..remove(WorkFromHomeLocationFilter.selectionKey);
    if (locations.isNotEmpty) {
      filters['workingLocation.id'] = [
        for (final location in locations) location.id,
      ];
    }
    return super.list(query.copyWith(filters: filters));
  }

  @override
  Future<Result<double>> calculateDuration({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
  }) => requestResult(() async {
    final data = await api.get(
      '$_endpoint/duration',
      query: {
        'employee': employeeId,
        'dateFrom': AttendanceRequestModel.date(dateFrom),
        'dateTo': AttendanceRequestModel.date(dateTo),
      },
    );
    if (data is! num) throw const FormatException('Invalid duration.');
    return data.toDouble();
  });
}
