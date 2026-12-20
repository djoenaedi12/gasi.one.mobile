import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/src/features/verification/data/local_verification_service.dart';
import 'package:gasione_plugin_auth/src/features/verification/domain/local_verification_method.dart';
import 'package:gasione_plugin_auth/src/features/verification/presentation/pages/local_verification_page.dart';
import 'package:gasione_plugin_auth/src/features/verification/presentation/pages/verification_setup_page.dart';
import 'package:gasione_plugin_auth/src/localization/l10n/auth_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  test(
    'preserves installed verification keys for PIN and biometrics',
    () async {
      SharedPreferences.setMockInitialValues({
        'verificationType': 'PIN',
        'pin': '123456',
      });
      final preferences = await SecurePreferences.open();
      final service = LocalVerificationService(preferences);

      expect(service.method, LocalVerificationMethod.pin);
      expect(await service.verifyPin('123456'), isTrue);
      expect(await service.verifyPin('000000'), isFalse);

      await service.saveBiometric();
      expect(preferences.getString('verificationType'), 'FINGERPRINT');
      expect(service.method, LocalVerificationMethod.biometric);
    },
  );

  test('PINs remain isolated when the active account changes', () async {
    SharedPreferences.setMockInitialValues({
      'code': 'ACME',
      'username': 'first',
    });
    final preferences = await SecurePreferences.open();
    final service = LocalVerificationService(preferences);
    await service.savePin('123456');
    await preferences.setString('username', 'second');
    expect(service.method, isNull);
    expect(await service.verifyPin('123456'), isFalse);
    await service.savePin('654321');
    await preferences.setString('username', 'first');
    expect(await service.verifyPin('123456'), isTrue);
    expect(await service.verifyPin('654321'), isFalse);
    expect(preferences.getString('pin'), isNull);
  });

  testWidgets('installed PIN unlocks the pre-Home destination', (tester) async {
    const portrait = Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = portrait;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({
      'verificationType': 'PIN',
      'pin': '123456',
    });
    final service = LocalVerificationService(
      await SecurePreferences.open(),
    );
    var verified = 0;
    await tester.pumpWidget(
      _app(
        LocalVerificationPage(
          verification: service,
          onVerified: (_) async => verified++,
          onSetupRequired: (_) async {},
          onUsePassword: (_) async {},
        ),
      ),
    );

    expect(find.text('Enter your PIN'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    final content = find.byKey(const Key('pin-unlock-content'));
    final viewport = find.byType(SingleChildScrollView);
    expect(
      tester.getCenter(content).dy,
      closeTo(tester.getCenter(viewport).dy, 1),
    );
    for (final digit in '000000'.split('')) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('The PIN you entered is incorrect.'), findsOneWidget);
    expect(verified, 0);

    tester.view.physicalSize = const Size(390, 500);
    await tester.pumpAndSettle();
    final footer = find.textContaining('©');
    expect(
      tester.getRect(footer).top,
      greaterThan(tester.getRect(content).bottom),
    );
    await tester.ensureVisible(footer);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(footer).bottom,
      lessThanOrEqualTo(tester.getRect(viewport).bottom),
    );
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = portrait;
    await tester.pumpAndSettle();
    for (final digit in '123456'.split('')) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(verified, 1);
  });

  testWidgets('forgot PIN uses the shared confirmation dialog', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({
      'verificationType': 'PIN',
      'pin': '123456',
    });
    final service = LocalVerificationService(
      await SecurePreferences.open(),
    );
    var passwordFallbacks = 0;
    await tester.pumpWidget(
      _app(
        LocalVerificationPage(
          verification: service,
          onVerified: (_) async {},
          onSetupRequired: (_) async {},
          onUsePassword: (_) async => passwordFallbacks++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final forgotPin = find.widgetWithText(AppButton, 'Forgot your PIN?');
    await tester.ensureVisible(forgotPin);
    await tester.tap(forgotPin);
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsOneWidget);
    expect(find.byType(AppConfirmationHeader), findsOneWidget);
    final cancel = find.widgetWithText(AppButton, 'Cancel');
    final proceed = find.widgetWithText(AppButton, 'Continue');
    expect(
      tester.widget<AppButton>(cancel).variant,
      AppButtonVariant.neutralOutline,
    );
    expect(tester.widget<AppButton>(proceed).variant, AppButtonVariant.primary);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(service.method, LocalVerificationMethod.pin);
    expect(passwordFallbacks, 0);
    await tester.tap(forgotPin);
    await tester.pumpAndSettle();
    await tester.tap(proceed);
    await tester.pumpAndSettle();
    expect(service.method, isNull);
    expect(passwordFallbacks, 1);
  });

  testWidgets('biometric unlock content is vertically centered', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'code': 'GASI',
      'username': 'agus',
    });
    final service = LocalVerificationService(
      await SecurePreferences.open(),
      checkBiometrics: () async => true,
      checkFace: () async => false,
      authenticate: (_) async => false,
    );
    await service.saveBiometric();
    await tester.pumpWidget(
      _app(
        LocalVerificationPage(
          verification: service,
          onVerified: (_) async {},
          onSetupRequired: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pageCenter = tester.getCenter(find.byType(Scaffold).first);
    final contentCenter = tester.getCenter(
      find.byKey(const Key('biometric-unlock-content')),
    );
    expect(contentCenter.dy, closeTo(pageCenter.dy, 1));
  });

  testWidgets('fresh login can create a PIN without credential confirmation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SecurePreferences.open();
    final service = LocalVerificationService(
      preferences,
      checkBiometrics: () async => false,
      checkFace: () async => false,
    );
    var completed = 0;
    await tester.pumpWidget(
      _app(
        VerificationSetupPage(
          verification: service,
          onCompleted: (_) async => completed++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Use a PIN'), findsOneWidget);
    expect(find.text('Use fingerprint or face'), findsNothing);
    expect(find.text('Skip — use my password each time'), findsOneWidget);
    await tester.tap(find.text('Use a PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Create your PIN'), findsOneWidget);
    expect(find.text('Your account is ready.'), findsOneWidget);
    for (final digit in '123456'.split('')) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    expect(find.text('Confirm your PIN'), findsOneWidget);
    expect(find.text('Enter the same 6 digits again.'), findsOneWidget);
    for (final digit in '123456'.split('')) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(preferences.getString('pin'), isNull);
    expect(await service.verifyPin('123456'), isTrue);
    expect(preferences.getString('verificationType'), 'PIN');
    expect(completed, 1);
  });

  testWidgets('fresh login can skip local verification', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SecurePreferences.open();
    final service = LocalVerificationService(
      preferences,
      checkBiometrics: () async => false,
      checkFace: () async => false,
    );
    var completed = 0;
    await tester.pumpWidget(
      _app(
        VerificationSetupPage(
          verification: service,
          onCompleted: (_) async => completed++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip — use my password each time'));
    await tester.pumpAndSettle();

    expect(service.skipped, isTrue);
    expect(completed, 1);
  });
}
