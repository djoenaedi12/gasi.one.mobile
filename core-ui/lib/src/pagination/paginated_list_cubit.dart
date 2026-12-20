import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

final class PaginatedListState<T, Q> {
  const PaginatedListState._({
    required this.query,
    this.items = const [],
    this.loading = false,
    this.hasNext = true,
    this.initialized = false,
    this.totalElements = 0,
    this.failure,
    this._nextPage = 0,
  });

  final Q query;
  final List<T> items;
  final bool loading;
  final bool hasNext;
  final bool initialized;
  final int totalElements;
  final Failure? failure;
  final int _nextPage;
}

/// Query-aware paging with stale-response protection and retryable pages.
class PaginatedListCubit<T, Q> extends Cubit<PaginatedListState<T, Q>> {
  PaginatedListCubit({
    required Q initialQuery,
    required this._loadPage,
  }) : super(PaginatedListState<T, Q>._(query: initialQuery));

  final Future<Result<PageResult<T>>> Function(Q query, int page) _loadPage;
  int _generation = 0;

  Future<void> refresh() => _fetch(state.query, reset: true);

  Future<void> nextPage() async {
    if (state.loading || !state.hasNext) return;
    await _fetch(state.query, reset: false);
  }

  Future<void> updateQuery(Q query) => _fetch(query, reset: true);

  Future<void> _fetch(Q query, {required bool reset}) async {
    if (isClosed) return;
    final generation = ++_generation;
    final previous = state;
    final pending = PaginatedListState<T, Q>._(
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
      result = await _loadPage(query, pending._nextPage);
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
          PaginatedListState<T, Q>._(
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
          PaginatedListState<T, Q>._(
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

  /// Clears rows and invalidates unfinished loads when the caller changes scope.
  void reset(Q query) {
    if (isClosed) return;
    _generation++;
    emit(PaginatedListState<T, Q>._(query: query));
  }
}
