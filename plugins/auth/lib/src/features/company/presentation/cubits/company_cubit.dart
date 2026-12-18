import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

enum CompanyPhase { idle, submitting, selected, failed }

class CompanyState {
  const CompanyState({this.phase = CompanyPhase.idle, this.failure});
  final CompanyPhase phase;
  final Failure? failure;
  bool get busy =>
      phase == CompanyPhase.submitting || phase == CompanyPhase.selected;
}

class CompanyCubit extends Cubit<CompanyState> {
  CompanyCubit(this._auth) : super(const CompanyState());
  final AuthProvider _auth;

  Future<void> submit(String code) async {
    if (isClosed || state.busy) return;
    emit(const CompanyState(phase: CompanyPhase.submitting));
    final result = await _auth.selectCompany(code);
    if (isClosed) return;

    if (result is Success<void>) {
      emit(const CompanyState(phase: CompanyPhase.selected));
      return;
    }

    final failed = result as FailureResult<void>;
    emit(CompanyState(phase: CompanyPhase.failed, failure: failed.failure));
  }

  void handoffFailed() {
    if (!isClosed) {
      emit(
        const CompanyState(
          phase: CompanyPhase.failed,
          failure: UnknownFailure(),
        ),
      );
    }
  }
}
