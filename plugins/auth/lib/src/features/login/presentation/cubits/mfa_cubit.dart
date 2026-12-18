import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

enum MfaPhase { idle, verifying, verified, resending, resent, failed }

final class MfaState {
  const MfaState({this.phase = MfaPhase.idle, this.failure, this.session});

  final MfaPhase phase;
  final Failure? failure;
  final AuthSessionReady? session;
  bool get busy => phase == MfaPhase.verifying || phase == MfaPhase.resending;
}

final class MfaCubit extends Cubit<MfaState> {
  MfaCubit(this._auth) : super(const MfaState());

  final AuthProvider _auth;

  Future<void> verify(String transactionId, String otp) async {
    if (isClosed || state.busy) return;
    emit(const MfaState(phase: MfaPhase.verifying));
    final result = await _auth.verifyOtp(
      transactionId: transactionId,
      otp: otp,
    );
    if (isClosed) return;

    if (result is Success<AuthSessionReady>) {
      emit(MfaState(phase: MfaPhase.verified, session: result.data));
      return;
    }

    final failed = result as FailureResult<AuthSessionReady>;
    emit(MfaState(phase: MfaPhase.failed, failure: failed.failure));
  }

  Future<void> resend(String transactionId) async {
    if (isClosed || state.busy) return;
    emit(const MfaState(phase: MfaPhase.resending));
    final result = await _auth.resendOtp(transactionId);
    if (isClosed) return;

    if (result is Success<void>) {
      emit(const MfaState(phase: MfaPhase.resent));
      return;
    }

    final failed = result as FailureResult<void>;
    emit(MfaState(phase: MfaPhase.failed, failure: failed.failure));
  }

  void handoffFailed() {
    if (!isClosed) {
      emit(const MfaState(phase: MfaPhase.failed, failure: UnknownFailure()));
    }
  }
}
