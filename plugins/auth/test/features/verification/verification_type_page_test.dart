import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/src/features/verification/domain/local_verification_method.dart';
import 'package:gasione_plugin_auth/src/features/verification/domain/local_verification_repository.dart';
import 'package:gasione_plugin_auth/src/features/verification/presentation/pages/verification_type_page.dart';
import 'package:gasione_plugin_auth/src/localization/l10n/auth_localizations.dart';

final class _Auth extends Fake implements AuthProvider {}

final class _Verification extends Fake implements LocalVerificationRepository {
  _Verification(this.method);

  @override
  LocalVerificationMethod? method;
  int authenticateCalls = 0;
  int verifyPinCalls = 0;

  @override
  Future<bool> get biometricsAvailable async => true;

  @override
  Future<bool> authenticate(String reason) async {
    authenticateCalls++;
    return true;
  }

  @override
  Future<bool> verifyPin(String value) async {
    verifyPinCalls++;
    return true;
  }

  @override
  Future<void> saveBiometric() async {
    method = LocalVerificationMethod.biometric;
  }
}

Widget _app(_Verification verification, {bool dialog = false}) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: const [Locale('en'), Locale('id')],
  localizationsDelegates: const [
    AuthLocalizations.delegate,
    AppLocalizations.delegate,
  ],
  theme: AppTheme.light(),
  home: dialog
      ? Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => VerificationTypePage(
                  auth: _Auth(),
                  verification: verification,
                  username: 'agus',
                  requireCurrentVerification: false,
                  asDialog: true,
                ),
              ),
              child: const Text('Open verification settings'),
            ),
          ),
        )
      : VerificationTypePage(
          auth: _Auth(),
          verification: verification,
          username: 'agus',
          requireCurrentVerification: false,
        ),
);

void main() {
  testWidgets('biometric to PIN opens PIN creation directly', (tester) async {
    final verification = _Verification(LocalVerificationMethod.biometric);
    await tester.pumpWidget(_app(verification));
    await tester.pumpAndSettle();

    await tester.tap(find.text('PIN'));
    await tester.pumpAndSettle();

    expect(find.text('Create your PIN'), findsOneWidget);
    expect(verification.authenticateCalls, 0);
    expect(verification.verifyPinCalls, 0);
  });

  testWidgets('PIN to biometric only authenticates the new biometric method', (
    tester,
  ) async {
    final verification = _Verification(LocalVerificationMethod.pin);
    await tester.pumpWidget(_app(verification));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use fingerprint or face'));
    await tester.pumpAndSettle();

    expect(verification.authenticateCalls, 1);
    expect(verification.verifyPinCalls, 0);
    expect(verification.method, LocalVerificationMethod.biometric);
  });

  testWidgets('unset verification opens PIN creation without password', (
    tester,
  ) async {
    final verification = _Verification(null);
    await tester.pumpWidget(_app(verification));
    await tester.pumpAndSettle();

    await tester.tap(find.text('PIN'));
    await tester.pumpAndSettle();

    expect(find.text('Create your PIN'), findsOneWidget);
    expect(find.text('Password'), findsNothing);
  });

  testWidgets('verification dialog opens PIN setup and returns on cancel', (
    tester,
  ) async {
    final verification = _Verification(LocalVerificationMethod.biometric);
    await tester.pumpWidget(_app(verification, dialog: true));
    await tester.tap(find.text('Open verification settings'));
    await tester.pumpAndSettle();

    expect(find.byType(AppDialogHeader), findsOneWidget);
    expect(find.text('Verification type'), findsOneWidget);
    expect(find.byType(AppCard), findsNothing);
    await tester.tap(find.text('PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Create your PIN'), findsOneWidget);
    expect(verification.authenticateCalls, 0);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
  });

  testWidgets('verification dialog saves biometrics and closes', (
    tester,
  ) async {
    final verification = _Verification(LocalVerificationMethod.pin);
    await tester.pumpWidget(_app(verification, dialog: true));
    await tester.tap(find.text('Open verification settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use fingerprint or face'));
    await tester.pumpAndSettle();
    expect(verification.method, LocalVerificationMethod.biometric);
    expect(verification.authenticateCalls, 1);
    expect(verification.verifyPinCalls, 0);
    expect(find.byType(AppDialog), findsNothing);
  });
}
