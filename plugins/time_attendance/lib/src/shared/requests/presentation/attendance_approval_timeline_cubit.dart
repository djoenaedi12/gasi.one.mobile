import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

final class AttendanceApprovalTimelineCubit
    extends Cubit<Result<List<WorkflowApprovalNode>>?> {
  AttendanceApprovalTimelineCubit(this._loadFlow) : super(null);

  final Future<Result<List<WorkflowApprovalNode>>> Function() _loadFlow;
  bool _loading = false;

  Future<void> load() async {
    if (_loading || isClosed) return;
    _loading = true;
    emit(null);
    try {
      final result = await _loadFlow();
      if (!isClosed) emit(result);
    } catch (_) {
      if (!isClosed) emit(const FailureResult(UnknownFailure()));
    } finally {
      _loading = false;
    }
  }
}
