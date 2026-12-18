import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/src/features/login/presentation/pages/mfa_page.dart';
import 'package:gasione_plugin_auth/src/features/recovery/domain/recovery_repository.dart';
import 'package:gasione_plugin_auth/src/features/recovery/domain/reset_link_context.dart';
import 'package:gasione_plugin_auth/src/features/recovery/presentation/pages/forgot_password_page.dart';
import 'package:gasione_plugin_auth/src/features/recovery/presentation/pages/new_password_page.dart';
import 'package:gasione_plugin_auth/src/localization/l10n/auth_localizations.dart';

final class _Auth extends Fake implements AuthProvider {
  Result<AuthSessionReady> otpResult = const Success(
    AuthSessionReady(AuthStatus.authenticated),
  );
  Result<void> resendResult = const Success<void>(null);
  Result<void> recoveryResult = const Success<void>(null);
  String? recoveredAccount;
  int verifyCalls = 0;
  int resendCalls = 0;
  int recoveryCalls = 0;

  @override
  Future<Result<AuthSessionReady>> verifyOtp({
    required String transactionId,
    required String otp,
  }) async {
    verifyCalls++;
    return otpResult;
  }

  @override
  Future<Result<void>> resendOtp(String transactionId) async {
    resendCalls++;
    return resendResult;
  }

  @override
  Future<Result<void>> recoverPassword(String username) async {
    recoveryCalls++;
    recoveredAccount = username;
    return recoveryResult;
  }
}

final class _Recovery implements RecoveryRepository {
  Result<ResetLinkContext> linkResult = const Success(
    ResetLinkContext(username: 'employee'),
  );
  Result<void> resetResult = const Success<void>(null);
  int resetCalls = 0;
  String? password;
  String? confirmation;

  @override
  Future<Result<ResetLinkContext>> validateResetLink(String token) async =>
      linkResult;

  @override
  Future<Result<void>> resetPassword(
    String token,
    String password,
    String confirmation,
  ) async {
    resetCalls++;
    this.password = password;
    this.confirmation = confirmation;
    return resetResult;
  }
}

Widget _app(Widget home) => MaterialApp(
  builder: AppLoading.init(),
  locale: const Locale('en'),
  supportedLocales: const [Locale('en'), Locale('id')],
  localizationsDelegates: const [
    AuthLocalizations.delegate,
    AppLocalizations.delegate,
  ],
  home: home,
);

void main() {
  testWidgets('MFA validates six digits and hands off a verified session', (
    tester,
  ) async {
    final auth = _Auth();
    var handoffs = 0;
    await tester.pumpWidget(
      _app(
        MfaPage(
          auth: auth,
          challenge: const AuthMfaRequired(
            transactionId: 'tx-1',
            receiver: 'e***@mail.test',
          ),
          onAuthenticated: (_, status) async {
            expect(status, AuthStatus.authenticated);
            handoffs++;
          },
          onReturnToLogin: (_) async {},
        ),
      ),
    );
    expect(find.text('Verify your email'), findsOneWidget);
    expect(find.text('We sent a 6-digit code to'), findsOneWidget);
    expect(find.text('e***@mail.test'), findsOneWidget);
    expect(
      find.text('Code not arriving? Check your spam folder'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField), '123');
    await tester.tap(find.text('Verify'));
    await tester.pump();
    expect(find.text('Enter the 6-digit verification code.'), findsOneWidget);
    expect(auth.verifyCalls, 0);

    await tester.enterText(find.byType(TextFormField), '123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(auth.verifyCalls, 1);
    expect(handoffs, 1);
  });

  testWidgets('expired countdown enables resend and reports success', (
    tester,
  ) async {
    final auth = _Auth();
    await tester.pumpWidget(
      _app(
        MfaPage(
          auth: auth,
          challenge: const AuthMfaRequired(
            transactionId: 'tx-1',
            receiver: 'e***@mail.test',
          ),
          onAuthenticated: (_, _) async {},
          onReturnToLogin: (_) async {},
        ),
      ),
    );
    await tester.tap(find.text('Resend code'));
    await tester.pumpAndSettle();
    expect(auth.resendCalls, 1);
    expect(find.text('The verification code has been resent.'), findsOneWidget);
  });

  testWidgets('password recovery validates and shows the sent state', (
    tester,
  ) async {
    final auth = _Auth();
    await tester.pumpWidget(_app(ForgotPasswordPage(auth: auth)));
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Back to sign in'), findsOneWidget);
    await tester.tap(find.text('Send reset link'));
    await tester.pump();
    expect(find.text('Enter your username to continue.'), findsOneWidget);
    expect(auth.recoveryCalls, 0);

    await tester.enterText(find.byType(TextFormField), 'employee');
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();
    expect(auth.recoveryCalls, 1);
    expect(auth.recoveredAccount, 'employee');
    expect(find.text('We sent you a link'), findsOneWidget);
    expect(
      find.text(
        'Open the email registered to this user and tap the link to set a new password.',
      ),
      findsOneWidget,
    );
    expect(find.text('Open email app'), findsOneWidget);
    expect(find.text('Resend link in 01:00'), findsOneWidget);
    expect(find.text('Resend link'), findsOneWidget);
    expect(
      find.text('Link not arriving? Check your spam folder'),
      findsOneWidget,
    );
  });

  testWidgets('new password validates and completes the reset link', (
    tester,
  ) async {
    final recovery = _Recovery();
    var completed = 0;
    await tester.pumpWidget(
      _app(
        NewPasswordPage(
          repository: recovery,
          token: 'reset-token',
          onComplete: (_) async => completed++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('employee'), findsOneWidget);
    expect(find.text('New password'), findsWidgets);
    expect(find.text('Confirm password'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Enter your password to continue.'), findsOneWidget);
    expect(recovery.resetCalls, 0);

    await tester.enterText(find.byType(TextFormField).at(0), 'new-secret');
    await tester.enterText(find.byType(TextFormField).at(1), 'new-secret');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(recovery.resetCalls, 1);
    expect(recovery.password, 'new-secret');
    expect(recovery.confirmation, 'new-secret');
    expect(completed, 1);
  });

  testWidgets('invalid reset link can return to sign in', (tester) async {
    final recovery = _Recovery()
      ..linkResult = const FailureResult(NotFoundFailure());
    var completed = 0;
    await tester.pumpWidget(
      _app(
        NewPasswordPage(
          repository: recovery,
          token: 'invalid-token',
          onComplete: (_) async => completed++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('This reset link is invalid or has expired.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();
    expect(completed, 1);
  });
}
