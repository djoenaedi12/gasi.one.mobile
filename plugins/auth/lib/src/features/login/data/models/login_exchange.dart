import 'auth_session_data.dart';

sealed class LoginExchange {
  const LoginExchange();
}

final class LoginSession extends LoginExchange {
  const LoginSession(this.session);

  final AuthSessionData session;
}

final class LoginMfaChallenge extends LoginExchange {
  const LoginMfaChallenge({
    required this.transactionId,
    required this.receiver,
    this.expiresInSeconds,
  });

  final String transactionId;
  final String receiver;
  final int? expiresInSeconds;
}
