import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

enum ForgotPasswordPhase { idle, submitting, sent, failed }

final class ForgotPasswordState {
  const ForgotPasswordState({
    this.phase = ForgotPasswordPhase.idle,
    this.failure,
  });

  final ForgotPasswordPhase phase;
  final Failure? failure;
  bool get busy => phase == ForgotPasswordPhase.submitting;
}

final class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._auth) : super(const ForgotPasswordState());

  final AuthProvider _auth;

  Future<void> submit(String username) async {
    if (isClosed || state.busy) return;
    emit(const ForgotPasswordState(phase: ForgotPasswordPhase.submitting));
    final result = await _auth.recoverPassword(username);
    if (isClosed) return;

    if (result is Success<void>) {
      emit(const ForgotPasswordState(phase: ForgotPasswordPhase.sent));
      return;
    }

    final failed = result as FailureResult<void>;
    emit(
      ForgotPasswordState(
        phase: ForgotPasswordPhase.failed,
        failure: failed.failure,
      ),
    );
  }
}
