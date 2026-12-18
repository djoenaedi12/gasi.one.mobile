import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

final class RequestListState<T> {
  const RequestListState._({
    required this.query,
    this.items = const [],
    this.loading = false,
    this.hasNext = true,
    this.initialized = false,
    this.totalElements = 0,
    this.failure,
    this._nextPage = 0,
  });

  final RequestQuery query;
  final List<T> items;
  final bool loading;
  final bool hasNext;
  final bool initialized;
  final int totalElements;
  final Failure? failure;
  final int _nextPage;
}

/// One instance per workspace mode retains search, filters, sort and pages.
final class RequestListCubit<T> extends Cubit<RequestListState<T>> {
  RequestListCubit({required RequestQuery initialQuery, required this._load})
    : super(RequestListState<T>._(query: initialQuery.copyWith(page: 0)));

  final Future<Result<PageResult<T>>> Function(RequestQuery) _load;
  int _generation = 0;

  Future<void> refresh() => _fetch(state.query, reset: true);

  Future<void> nextPage() async {
    if (state.loading || !state.hasNext) return;
    await _fetch(state.query, reset: false);
  }

  Future<void> setQuery({
    String? search,
    Map<String, Object?>? filters,
    List<String>? sort,
  }) => _fetch(
    state.query.copyWith(search: search, filters: filters, sort: sort, page: 0),
    reset: true,
  );

  Future<void> _fetch(RequestQuery query, {required bool reset}) async {
    if (isClosed) return;
    final generation = ++_generation;
    final previous = state;
    final pending = RequestListState<T>._(
      query: query,
      items: reset ? const [] : previous.items,
      loading: true,
      hasNext: reset || previous.hasNext,
      initialized: previous.initialized,
      totalElements: previous.totalElements,
      nextPage: reset ? 0 : previous._nextPage,
    );
    emit(pending);

    Result<PageResult<T>> result;
    try {
      result = await _load(query.copyWith(page: pending._nextPage));
      if (result case Success<PageResult<T>>(:final data)
          when !reset && data.page < pending._nextPage) {
        result = FailureResult<PageResult<T>>(const InvalidResponseFailure());
      }
    } catch (_) {
      result = const FailureResult(UnknownFailure());
    }
    if (isClosed || generation != _generation) return;

    switch (result) {
      case Success<PageResult<T>>(:final data):
        emit(
          RequestListState<T>._(
            query: query,
            items: List.unmodifiable([...pending.items, ...data.content]),
            hasNext: data.hasNext,
            initialized: true,
            totalElements: data.totalElements,
            nextPage: data.page + 1,
          ),
        );
      case FailureResult<PageResult<T>>(:final failure):
        emit(
          RequestListState<T>._(
            query: query,
            items: pending.items,
            hasNext: pending.hasNext,
            initialized: true,
            totalElements: pending.totalElements,
            nextPage: pending._nextPage,
            failure: failure,
          ),
        );
    }
  }

  /// Clears sensitive rows immediately when the host changes company/session.
  void clear() {
    if (isClosed) return;
    _generation++;
    final query = state.query;
    emit(
      RequestListState<T>._(
        query: RequestQuery(mode: query.mode, size: query.size),
      ),
    );
  }
}
