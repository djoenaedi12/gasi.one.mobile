import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../domain/attendance_record.dart';
import '../domain/attendance_record_repository.dart';

sealed class AttendanceRecordState {
  const AttendanceRecordState();
}

final class AttendanceRecordIdle extends AttendanceRecordState {
  const AttendanceRecordIdle();
}

final class AttendanceRecordLoading extends AttendanceRecordState {
  const AttendanceRecordLoading();
}

final class AttendanceRecordReady extends AttendanceRecordState {
  const AttendanceRecordReady(this.record);
  final AttendanceRecord record;
}

final class AttendanceRecordFailed extends AttendanceRecordState {
  const AttendanceRecordFailed(this.failure);
  final Failure failure;
}

final class AttendanceRecordCubit extends Cubit<AttendanceRecordState> {
  AttendanceRecordCubit(this._repository) : super(const AttendanceRecordIdle());

  final AttendanceRecordRepository _repository;
  int _generation = 0;

  Future<void> load({required int? employeeId, required DateTime? date}) async {
    if (isClosed) return;
    final generation = ++_generation;
    if (employeeId == null || date == null) {
      emit(const AttendanceRecordIdle());
      return;
    }
    emit(const AttendanceRecordLoading());
    Result<AttendanceRecord> result;
    try {
      result = await _repository.findForDate(
        employeeId: employeeId,
        date: date,
      );
    } catch (_) {
      result = const FailureResult(UnknownFailure());
    }
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Success<AttendanceRecord>(:final data) => AttendanceRecordReady(data),
      FailureResult<AttendanceRecord>(:final failure) => AttendanceRecordFailed(
        failure,
      ),
    });
  }
}
