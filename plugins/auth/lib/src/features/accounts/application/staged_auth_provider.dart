import 'package:gasione_core_api/gasione_core_api.dart';

/// Company selection is staged; only a successful credential exchange commits it.
final class StagedAuthProvider implements AuthProvider {
  StagedAuthProvider({
    required this.delegate,
    required this.select,
    required this.clear,
    required this.rollback,
  });
  final AuthProvider delegate;
  final Future<Result<void>> Function(String) select;
  final Future<void> Function() clear;
  final Future<void> Function() rollback;
  @override
  Future<AuthStatus> restore() async => AuthStatus.companyRequired;
  @override
  Future<Result<void>> selectCompany(String code) => select(code);
  @override
  Future<Result<void>> clearCompany() async {
    await clear();
    return const Success(null);
  }

  @override
  Future<Result<AuthSignInOutcome>> signIn({
    required String username,
    required String password,
  }) async {
    final result = await delegate.signIn(
      username: username,
      password: password,
    );
    if (result is FailureResult<AuthSignInOutcome>) await rollback();
    return result;
  }

  @override
  Future<Result<AuthSessionReady>> verifyOtp({
    required String transactionId,
    required String otp,
  }) async {
    final result = await delegate.verifyOtp(
      transactionId: transactionId,
      otp: otp,
    );
    if (result is FailureResult<AuthSessionReady>) await rollback();
    return result;
  }

  @override
  Future<Result<void>> resendOtp(String transactionId) =>
      delegate.resendOtp(transactionId);
  @override
  Future<Result<void>> recoverPassword(String username) =>
      delegate.recoverPassword(username);
  @override
  Future<Result<void>> verifyCredentials({
    required String username,
    required String password,
  }) => delegate.verifyCredentials(username: username, password: password);
  @override
  Future<Result<void>> signOut() => delegate.signOut();
  @override
  Future<Result<void>> clearSession() => delegate.clearSession();
}
