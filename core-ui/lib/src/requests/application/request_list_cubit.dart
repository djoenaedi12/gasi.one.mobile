import 'package:gasione_core_api/gasione_core_api.dart';

import '../../pagination/paginated_list_cubit.dart';

typedef RequestListState<T> = PaginatedListState<T, RequestQuery>;

/// One instance per workspace mode retains search, filters, sort and pages.
final class RequestListCubit<T> extends PaginatedListCubit<T, RequestQuery> {
  RequestListCubit({
    required RequestQuery initialQuery,
    required Future<Result<PageResult<T>>> Function(RequestQuery) load,
  }) : super(
         initialQuery: initialQuery.copyWith(page: 0),
         loadPage: (query, page) => load(query.copyWith(page: page)),
       );

  Future<void> setQuery({
    String? search,
    Map<String, Object?>? filters,
    List<String>? sort,
  }) => updateQuery(
    state.query.copyWith(search: search, filters: filters, sort: sort, page: 0),
  );

  /// Clears sensitive rows immediately when the host changes company/session.
  void clear() =>
      reset(RequestQuery(mode: state.query.mode, size: state.query.size));
}
