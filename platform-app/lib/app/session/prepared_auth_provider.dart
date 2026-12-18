import 'package:gasione_core_api/gasione_core_api.dart';

/// Adds the host's business-session preparation to an auth provider.
///
/// The auth package owns login and MFA. The host loads business context before
/// reporting a ready session for regular sign-in or add account.
final class PreparedAuthProvider implements AuthProvider {
  const PreparedAuthProvider({
    required this.delegate,
    required this.prepareSession,
  });

  final AuthProvider delegate;
  final Future<Result<AuthStatus>> Function() prepareSession;

  @override
  Future<AuthStatus> restore() => delegate.restore();

  @override
  Future<Result<void>> selectCompany(String code) {
    return delegate.selectCompany(code);
  }

  @override
  Future<Result<void>> clearCompany() => delegate.clearCompany();

  @override
  Future<Result<AuthSignInOutcome>> signIn({
    required String username,
    required String password,
  }) async {
    final signInResult = await delegate.signIn(
      username: username,
      password: password,
    );
    if (signInResult is! Success<AuthSignInOutcome>) {
      return signInResult;
    }
    if (signInResult.data is AuthMfaRequired) {
      return signInResult;
    }

    final preparationResult = await prepareSession();
    return _toReadySession(preparationResult);
  }

  @override
  Future<Result<AuthSessionReady>> verifyOtp({
    required String transactionId,
    required String otp,
  }) async {
    final otpResult = await delegate.verifyOtp(
      transactionId: transactionId,
      otp: otp,
    );
    if (otpResult is FailureResult<AuthSessionReady>) {
      return otpResult;
    }

    final preparationResult = await prepareSession();
    return _toReadySession(preparationResult);
  }

  Result<AuthSessionReady> _toReadySession(
    Result<AuthStatus> preparationResult,
  ) {
    if (preparationResult is Success<AuthStatus>) {
      return Success(AuthSessionReady(preparationResult.data));
    }

    final failed = preparationResult as FailureResult<AuthStatus>;
    return FailureResult(failed.failure);
  }

  @override
  Future<Result<void>> resendOtp(String transactionId) {
    return delegate.resendOtp(transactionId);
  }

  @override
  Future<Result<void>> recoverPassword(String username) {
    return delegate.recoverPassword(username);
  }

  @override
  Future<Result<void>> verifyCredentials({
    required String username,
    required String password,
  }) {
    return delegate.verifyCredentials(username: username, password: password);
  }

  @override
  Future<Result<void>> signOut() => delegate.signOut();

  @override
  Future<Result<void>> clearSession() => delegate.clearSession();
}
