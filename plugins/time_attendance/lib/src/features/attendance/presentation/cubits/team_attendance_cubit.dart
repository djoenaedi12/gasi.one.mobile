import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../domain/team/team_attendance.dart';

final class TeamAttendanceCubit extends Cubit<Result<TeamAttendanceSnapshot>?> {
  TeamAttendanceCubit(this._repository, this._contextProvider) : super(null);

  final TeamAttendanceRepository _repository;
  final BusinessContextProvider _contextProvider;
  int _generation = 0;
  Future<void>? _loading;

  Future<void> load() =>
      _loading ??= _load().whenComplete(() => _loading = null);

  Future<void> _load() async {
    if (isClosed) return;
    final generation = ++_generation;
    final active = _contextProvider.activeContext;
    emit(null);
    if (active == null) {
      emit(const FailureResult(CancelledFailure()));
      return;
    }

    Result<TeamAttendanceSnapshot> result;
    try {
      result = await _repository.loadToday(
        active: active,
        now: DateTime.now(),
        isCancelled: () => isClosed || generation != _generation,
      );
    } catch (_) {
      result = const FailureResult(UnknownFailure());
    }
    if (isClosed || generation != _generation) return;
    final current = _contextProvider.activeContext;
    final sameSession =
        current?.sessionId == active.sessionId &&
        current?.company.code == active.company.code &&
        current?.company.baseUrl == active.company.baseUrl &&
        current?.employee.id == active.employee.id;
    emit(sameSession ? result : const FailureResult(CancelledFailure()));
  }
}
