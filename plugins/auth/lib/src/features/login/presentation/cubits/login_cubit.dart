import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

enum LoginPhase { idle, submitting, sessionReady, mfaRequired, failed }

final class LoginState {
  const LoginState({this.phase = LoginPhase.idle, this.failure, this.outcome});

  final LoginPhase phase;
  final Failure? failure;
  final AuthSignInOutcome? outcome;
  bool get busy => phase == LoginPhase.submitting;
}

final class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._auth) : super(const LoginState());

  final AuthProvider _auth;

  Future<void> submit(String username, String password) async {
    if (isClosed || state.busy) return;
    emit(const LoginState(phase: LoginPhase.submitting));
    final result = await _auth.signIn(username: username, password: password);
    if (isClosed) return;

    if (result is Success<AuthSignInOutcome>) {
      final outcome = result.data;
      final nextPhase = outcome is AuthMfaRequired
          ? LoginPhase.mfaRequired
          : LoginPhase.sessionReady;
      emit(LoginState(phase: nextPhase, outcome: outcome));
      return;
    }

    final failed = result as FailureResult<AuthSignInOutcome>;
    emit(LoginState(phase: LoginPhase.failed, failure: failed.failure));
  }

  void handoffComplete() {
    if (!isClosed) emit(const LoginState());
  }

  void handoffFailed() {
    if (!isClosed) {
      emit(
        const LoginState(phase: LoginPhase.failed, failure: UnknownFailure()),
      );
    }
  }
}
