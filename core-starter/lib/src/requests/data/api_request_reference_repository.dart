import 'package:gasione_core_api/gasione_core_api.dart';

import 'request_api.dart';

final class ApiRequestReferenceRepository
    implements RequestReferenceRepository {
  ApiRequestReferenceRepository(this.api);
  final RequestApi api;
  @override
  Future<Result<PageResult<RequestReference>>> list(
    RequestReferenceKind kind, {
    String search = '',
    int page = 0,
    int size = 20,
    Map<String, Object?> filters = const {},
  }) => requestResult(() async {
    if (kind == RequestReferenceKind.employee &&
        const ['id', 'attribute', 'attributeDept'].any(
          (key) =>
              filters[key] is Iterable && (filters[key] as Iterable).isEmpty,
        )) {
      return PageResult<RequestReference>(
        content: const [],
        page: page,
        size: size,
        totalElements: 0,
        totalPages: 0,
      );
    }
    final endpoint = switch (kind) {
      RequestReferenceKind.employee => '/api/v1/employee',
      RequestReferenceKind.subordinate => '/api/v1/employee/subordinate',
      RequestReferenceKind.workingLocation => '/api/v1/working-location',
      RequestReferenceKind.shift => '/api/v1/shift',
    };
    final queryFilters = {
      if (kind == RequestReferenceKind.shift) 'showInRequest': true,
      ...filters,
    };
    // Shift filters may explicitly omit the requestability constraint to
    // include shifts from existing requests.
    if (kind == RequestReferenceKind.shift &&
        queryFilters['showInRequest'] == null) {
      queryFilters.remove('showInRequest');
    }
    return requestPage(
      await api.get(
        endpoint,
        query: {
          ...queryFilters,
          'page': page < 0 ? 0 : page,
          'size': size.clamp(1, 100),
          if (search.isNotEmpty) 'name.like': search,
        },
      ),
      (row) => RequestReference(
        id: requestInt(row, 'id'),
        label: requestString(row, 'name'),
        code: row['code'] as String?,
        subtitle: switch (kind) {
          RequestReferenceKind.workingLocation => row['address'] as String?,
          RequestReferenceKind.shift => requestShiftSubtitle(row),
          _ => null,
        },
        version: row['version'] is int ? row['version'] as int : null,
        eligible:
            kind != RequestReferenceKind.shift ||
            queryFilters['showInRequest'] != true ||
            row['show_in_request'] != false,
      ),
    );
  });
}
