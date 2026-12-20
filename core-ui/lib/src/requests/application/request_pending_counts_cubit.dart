import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

typedef RequestPendingCounts = ({int? submission, int? approval});

typedef _Session = ({String id, String company, String baseUrl, String user});

final class RequestPendingCountsCubit<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft
>
    extends Cubit<RequestPendingCounts> {
  RequestPendingCountsCubit(
    this._repository,
    this._contextProvider, {
    bool loadInitially = true,
  }) : _session = _sessionOf(_contextProvider.activeContext),
       super(_emptyCounts) {
    _contextChanges = _contextProvider.contextChanges.listen(_contextChanged);
    if (loadInitially) unawaited(refresh());
  }

  static const RequestPendingCounts _emptyCounts = (
    submission: null,
    approval: null,
  );
  final WorkflowRequestRepository<T, D> _repository;
  final BusinessContextProvider _contextProvider;
  late final StreamSubscription<ActiveBusinessContext?> _contextChanges;
  _Session? _session;
  final _latestReads = <RequestMode, Object>{};

  static bool _isPendingFirstPage(RequestQuery query) {
    if (query.filters[requestStatusFilterKey(query.mode)] case ['PENDING']) {
      return query.page == 0 &&
          query.search.isEmpty &&
          query.filters.length == 1;
    }
    return false;
  }

  /// A first page containing only pending requests also supplies its tab badge.
  Future<Result<PageResult<T>>> loadList(RequestQuery query) {
    if (!_isPendingFirstPage(query)) {
      return _repository.list(query);
    }
    return _readPendingPage(query, fallbackOnFailure: true);
  }

  Future<void> refresh({RequestQuery? refreshingList}) async {
    await Future.wait([
      for (final mode in RequestMode.values)
        if (refreshingList == null ||
            mode != refreshingList.mode ||
            !_isPendingFirstPage(refreshingList))
          _refreshCount(mode),
    ]);
  }

  Future<void> _refreshCount(RequestMode mode) async {
    await _readPendingPage(
      RequestQuery(mode: mode, filters: requestPendingFilters(mode), size: 1),
    );
  }

  Future<Result<PageResult<T>>> _readPendingPage(
    RequestQuery query, {
    bool fallbackOnFailure = false,
  }) async {
    final session = _session;
    if (isClosed ||
        session == null ||
        session != _sessionOf(_contextProvider.activeContext)) {
      return const FailureResult(CancelledFailure());
    }
    final mode = query.mode;
    final read = Object();
    _latestReads[mode] = read;
    Result<PageResult<T>> result;
    try {
      result = await _repository.list(query);
    } catch (_) {
      result = const FailureResult(UnknownFailure());
    }
    if (isClosed || session != _sessionOf(_contextProvider.activeContext)) {
      return const FailureResult(CancelledFailure());
    }
    if (_latestReads[mode] != read) return result;
    switch (result) {
      case Success(:final data):
        emit((
          submission: mode == RequestMode.submission
              ? data.totalElements
              : state.submission,
          approval: mode == RequestMode.approval
              ? data.totalElements
              : state.approval,
        ));
      case FailureResult(:final failure):
        if (fallbackOnFailure && failure is! CancelledFailure) {
          unawaited(_refreshCount(mode));
        }
    }
    return result;
  }

  void _contextChanged(ActiveBusinessContext? context) {
    final session = _sessionOf(context);
    if (session == _session) return;
    _session = session;
    _latestReads.clear();
    emit(_emptyCounts);
    unawaited(refresh());
  }

  static _Session? _sessionOf(ActiveBusinessContext? context) => context == null
      ? null
      : (
          id: context.sessionId,
          company: context.company.code,
          baseUrl: context.company.baseUrl,
          user: context.username,
        );

  @override
  Future<void> close() async {
    _latestReads.clear();
    await _contextChanges.cancel();
    await super.close();
  }
}
