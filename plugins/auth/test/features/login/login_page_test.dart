import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/src/features/accounts/domain/account_key.dart';
import 'package:gasione_plugin_auth/src/features/login/domain/login_branding.dart';
import 'package:gasione_plugin_auth/src/features/login/domain/login_notice.dart';
import 'package:gasione_plugin_auth/src/features/login/domain/saved_account.dart';
import 'package:gasione_plugin_auth/src/features/login/presentation/pages/login_page.dart';
import 'package:gasione_plugin_auth/src/localization/l10n/auth_localizations.dart';

final class _Auth extends Fake implements AuthProvider {
  Future<Result<AuthSignInOutcome>> Function(String, String)? onSignIn;
  int calls = 0;

  @override
  Future<Result<AuthSignInOutcome>> signIn({
    required String username,
    required String password,
  }) {
    calls++;
    return onSignIn!(username, password);
  }
}

Widget _app({
  required _Auth auth,
  Future<void> Function(BuildContext, AuthStatus)? onAuthenticated,
  Future<void> Function(BuildContext, AuthMfaRequired)? onMfa,
  Future<void> Function(BuildContext)? onChangeCompany,
  Future<void> Function(BuildContext)? onDifferentUser,
  LoginNotice? notice,
  Future<void> Function(LoginNotice)? onDismissNotice,
  SavedAccount? account,
}) => MaterialApp(
  builder: AppLoading.init(),
  locale: const Locale('en'),
  supportedLocales: const [Locale('en'), Locale('id')],
  localizationsDelegates: const [
    AuthLocalizations.delegate,
    AppLocalizations.delegate,
  ],
  home: LoginPage(
    auth: auth,
    loadBranding: () async => const LoginBranding(
      companyName: 'Acme',
      appName: 'Acme People',
      welcomeText: '',
    ),
    loadNotice: () async => notice,
    dismissNotice: onDismissNotice ?? (_) async {},
    onAuthenticated: onAuthenticated ?? (_, _) async {},
    onMfaRequired: onMfa ?? (_, _) async {},
    onForgotPassword: (_) async {},
    onChangeCompany: onChangeCompany ?? (_) async {},
    onLanguageChanged: (_, _) async {},
    onDifferentUser: onDifferentUser,
    account: account,
  ),
);

void main() {
  testWidgets('uses shared notice and password visibility controls', (
    tester,
  ) async {
    const notice = LoginNotice(
      id: 1,
      version: 1,
      subject: 'Maintenance notice',
      content: '<p>Service maintenance tonight.</p>',
    );
    LoginNotice? dismissed;
    await tester.pumpWidget(
      _app(
        auth: _Auth(),
        notice: notice,
        onDismissNotice: (value) async => dismissed = value,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppWarningBanner), findsOneWidget);
    expect(find.text(notice.subject), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(dismissed, notice);
    expect(find.byType(AppWarningBanner), findsNothing);

    expect(find.byType(AppPasswordVisibilityButton), findsOneWidget);
    final password = find.byType(TextField).last;
    expect(tester.widget<TextField>(password).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(password).obscureText, isFalse);
  });

  testWidgets('validates fields and keeps credentials after a typed failure', (
    tester,
  ) async {
    final auth = _Auth()
      ..onSignIn = (_, _) async =>
          const FailureResult(UnauthorizedFailure(code: 'INVALID_CREDENTIALS'));
    await tester.pumpWidget(_app(auth: auth));
    await tester.pumpAndSettle();

    expect(find.byType(Card), findsNothing);
    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter your username to continue.'), findsOneWidget);
    expect(find.text('Enter your password to continue.'), findsOneWidget);
    expect(auth.calls, 0);

    await tester.enterText(find.byType(TextFormField).at(0), 'employee');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(auth.calls, 1);
    expect(find.text('Incorrect username or password.'), findsOneWidget);
    expect(find.byType(AppResultContent), findsOneWidget);
    expect(find.text('employee'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AppResultContent), findsNothing);
    expect(find.text('employee'), findsOneWidget);
  });

  testWidgets('blocks duplicate submits and hands off a ready session once', (
    tester,
  ) async {
    final pending = Completer<Result<AuthSignInOutcome>>();
    final auth = _Auth()..onSignIn = (_, _) => pending.future;
    var handoffs = 0;
    await tester.pumpWidget(
      _app(
        auth: auth,
        onAuthenticated: (_, status) async {
          expect(status, AuthStatus.authenticated);
          handoffs++;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'employee');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();
    expect(auth.calls, 1);

    pending.complete(const Success(AuthSessionReady(AuthStatus.authenticated)));
    await tester.pumpAndSettle();
    expect(handoffs, 1);
  });

  testWidgets('passes an MFA challenge without creating a navigation policy', (
    tester,
  ) async {
    final auth = _Auth()
      ..onSignIn = (_, _) async => const Success(
        AuthMfaRequired(
          transactionId: 'tx-1',
          receiver: 'e***@mail.test',
          expiresInSeconds: 90,
        ),
      );
    AuthMfaRequired? observed;
    await tester.pumpWidget(
      _app(auth: auth, onMfa: (_, challenge) async => observed = challenge),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'employee');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(observed?.transactionId, 'tx-1');
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('change company is an explicit action', (tester) async {
    final auth = _Auth();
    var changed = 0;
    await tester.pumpWidget(
      _app(auth: auth, onChangeCompany: (_) async => changed++),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Change'));
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    expect(changed, 1);
  });

  testWidgets('saved account renders the welcome-back mode', (tester) async {
    String? submittedUsername;
    String? submittedPassword;
    final auth = _Auth()
      ..onSignIn = (username, password) async {
        submittedUsername = username;
        submittedPassword = password;
        return const FailureResult(
          UnauthorizedFailure(code: 'INVALID_CREDENTIALS'),
        );
      };
    await tester.pumpWidget(
      _app(
        auth: auth,
        account: const SavedAccount(
          key: AccountKey('GASI', 'agus'),
          displayName: 'Agus',
        ),
        onDifferentUser: (_) async {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Agus'), findsOneWidget);
    expect(find.text('Username'), findsNothing);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('Sign in as a different user'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'secret');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(submittedUsername, 'agus');
    expect(submittedPassword, 'secret');
  });
}
