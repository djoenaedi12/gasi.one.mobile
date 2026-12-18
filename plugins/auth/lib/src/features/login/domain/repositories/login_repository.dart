import 'package:gasione_core_api/gasione_core_api.dart';

import '../login_branding.dart';
import '../login_notice.dart';

abstract interface class LoginRepository {
  bool get hasActiveSession;

  Future<LoginBranding> branding();

  Future<LoginNotice?> notice();

  Future<void> dismissNotice(LoginNotice notice);

  Future<Result<AuthSignInOutcome>> signIn({
    required String username,
    required String password,
  });

  Future<Result<AuthSessionReady>> verifyOtp({
    required String transactionId,
    required String otp,
  });

  Future<Result<void>> resendOtp(String transactionId);

  Future<Result<void>> recoverPassword(String username);

  Future<Result<void>> verifyCredentials({
    required String username,
    required String password,
  });

  Future<Result<void>> signOut();

  Future<Result<void>> clearSession();

  /// Invalidates in-flight token work after company storage cleared the keys.
  Future<Result<void>> invalidateSession();

  void cancelPendingOperations();

  void dispose();
}
