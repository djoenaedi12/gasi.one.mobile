import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';
import '../domain/attendance_request_repository.dart';
import '../domain/attendance_request_query.dart';

typedef AttendancePendingCounts = ({int? submission, int? approval});

typedef _Session = ({String id, String company, String baseUrl, String user});

final class AttendancePendingCountsCubit<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft
>
    extends Cubit<AttendancePendingCounts> {
  AttendancePendingCountsCubit(this._repository, this._contextProvider)
    : _session = _sessionOf(_contextProvider.activeContext),
      super(_emptyCounts) {
    _contextChanges = _contextProvider.contextChanges.listen(_contextChanged);
    unawaited(refresh());
  }

  static const AttendancePendingCounts _emptyCounts = (
    submission: null,
    approval: null,
  );
  final AttendanceRequestRepository<T, D> _repository;
  final BusinessContextProvider _contextProvider;
  late final StreamSubscription<ActiveBusinessContext?> _contextChanges;
  _Session? _session;
  int _generation = 0;

  Future<void> refresh() async {
    final session = _session;
    if (isClosed ||
        session == null ||
        session != _sessionOf(_contextProvider.activeContext)) {
      return;
    }
    final generation = ++_generation;
    final (submission, approval) = await (
      _load(RequestMode.submission),
      _load(RequestMode.approval),
    ).wait;
    if (isClosed ||
        generation != _generation ||
        session != _sessionOf(_contextProvider.activeContext)) {
      return;
    }
    emit((
      submission: submission ?? state.submission,
      approval: approval ?? state.approval,
    ));
  }

  Future<int?> _load(RequestMode mode) async {
    try {
      final result = await _repository.list(
        RequestQuery(
          mode: mode,
          filters: attendancePendingFilters(mode),
          size: 1,
        ),
      );
      return switch (result) {
        Success<PageResult<T>>(:final data) => data.totalElements,
        FailureResult<PageResult<T>>() => null,
      };
    } catch (_) {
      return null;
    }
  }

  void _contextChanged(ActiveBusinessContext? context) {
    final session = _sessionOf(context);
    if (session == _session) return;
    _session = session;
    _generation++;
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
    _generation++;
    await _contextChanges.cancel();
    await super.close();
  }
}
