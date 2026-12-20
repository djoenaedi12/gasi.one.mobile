import 'dart:async';
import 'dart:io';

import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/legacy_epc.dart';
import 'package:epeoplecare/model/verification_type.dart';
import 'package:epeoplecare/provider/api_provider.dart';
import 'package:epeoplecare/src/legacy_theme.dart';
import 'package:epeoplecare/view/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';
import 'package:gasione_plugin_business_context/gasione_plugin_business_context.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _runtime = AppRuntime(
  info: AppInfo(
    appName: 'GASI',
    packageName: 'test.gasi',
    version: '1.0.0',
    buildNumber: '1',
  ),
  deviceId: 'device',
  security: DeviceSecurity(unsafeDevice: false, signatureValid: true),
);

class _Push implements PushTokenProvider {
  @override
  Future<String?> getToken() async => null;
  @override
  Stream<String> get tokenRefreshes => const Stream.empty();
}

BusinessContext _snapshot() => BusinessContext(
  user: BusinessUser(
    id: 7,
    username: 'employee',
    name: 'Employee',
    deviceId: 'device',
    menus: const [],
    permissions: const {},
    compatibilityPayload: {
      'id': 7,
      'username': 'employee',
      'name': 'Employee',
      'roles': <Object?>[],
      'login_failure': 0,
      'enabled': true,
    },
  ),
  license: BusinessLicense(
    value: 'license',
    expiryDate: '2030-01-01',
    modules: ['attendance'],
    companyCode: 'ACME',
    hostName: 'tenant.test',
  ),
  serverTimezone: '+08:00',
  showDisabledMenu: false,
  switchAccountEnabled: true,
  isManager: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SecurePreferences preferences;
  late AuthSession auth;
  late LegacyEpcModule module;
  var restarts = 0;
  var legacyExpirations = 0;

  setUp(() async {
    restarts = 0;
    legacyExpirations = 0;
    SharedPreferences.setMockInitialValues({
      'cameraPreference': '',
      'isClient': '1',
      'code': 'ACME',
      'name': 'Acme',
      'url': 'https://tenant.test',
      'client_id': 'client',
      'client_secret': 'secret',
      'isLogin': '1',
      'username': 'employee',
      'access_token': 'token',
      'refresh_token': 'refresh',
    });
    FlutterSecureStorage.setMockInitialValues({});
    preferences = await SecurePreferences.open();
    auth = AuthSession(
      directory: const AuthDirectoryConfiguration(
        baseUrl: 'https://directory.test',
        clientId: 'client',
        clientSecret: 'secret',
        username: 'test',
        password: 'test',
      ),
      runtime: _runtime,
      preferences: preferences,
      language: () => 'en',
    );
    module = LegacyEpcModule(
      preferences: preferences,
      runtime: _runtime,
      notifications: _Push(),
      navigatorKey: GlobalKey<NavigatorState>(),
      language: 'en',
      restartApp: () => restarts++,
      directoryUrl: 'https://directory.test',
      directoryToken: () async => 'directory-token',
      auth: auth,
    );
    module.bindAccounts(
      switchAccount: auth.switchAccount,
      onAuthenticated: (_, _) async {},
    );
    module.bindSessionRecovery(() async => legacyExpirations++);
  });
  tearDown(() async {
    module.dispose();
    auth.dispose();
  });

  test('legacy PIN and session actions use the shared auth service', () async {
    expect(Config.authProvider, same(auth));
    Config.restartApp!();
    expect(restarts, 1);
    expect(Config.cameraPreference, Platform.isIOS ? 'inapp' : 'system');
    await auth.verification.savePin('123456');
    expect(await Config.verifyLocalPin!('000000'), false);
    expect(await Config.verifyLocalPin!('123456'), true);
    expect(Config.openVerificationSettings, isNotNull);
    expect(Config.openChangePin, isNotNull);
    expect(Config.openAccounts, isNotNull);
    expect(Config.companyRoute, AuthRoutes.company);
    expect(Config.loginRoute, AuthRoutes.login);

    final result = await Config.authProvider!.clearSession();
    expect(result, isA<Success<void>>());
    expect(auth.hasActiveSession, false);
    expect(preferences.getString('access_token'), isNull);
    expect(preferences.getString('isLogin'), '0');
  });

  testWidgets(
    'legacy account switch and verification open shared auth dialogs',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: const [
            AuthLocalizations.delegate,
            AppLocalizations.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  TextButton(
                    onPressed: () => Config.openAccounts!(context),
                    child: const Text('Switch account'),
                  ),
                  TextButton(
                    onPressed: () => Config.openVerificationSettings!(context),
                    child: const Text('Verification settings'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Switch account'));
      await tester.pumpAndSettle();
      expect(find.byType(AuthAccountsDialog), findsOneWidget);
      expect(find.byType(AppDialog), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.byType(AuthAccountsDialog), findsNothing);

      await tester.tap(find.text('Verification settings'));
      await tester.pumpAndSettle();
      expect(find.byType(AuthVerificationSettingsDialog), findsOneWidget);
      expect(find.byType(AppDialog), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.byType(AuthVerificationSettingsDialog), findsNothing);
    },
  );

  test('legacy 401 requests bridge recovery without clearing auth', () async {
    ApiProvider().responseHandler(http.Response('{}', 401));
    await Future<void>.delayed(Duration.zero);

    expect(legacyExpirations, 1);
    expect(auth.hasActiveSession, isTrue);
    expect(preferences.getString('access_token'), 'token');
    expect(preferences.getString('isLogin'), '1');
  });

  test(
    'feature snapshot prepares Home without repeating legacy user API calls',
    () async {
      final snapshot = _snapshot();
      await auth.verification.savePin('123456');
      await http.runWithClient(
        () async {
          await module.installBusinessContext(snapshot);
        },
        () => MockClient((_) => throw StateError('Unexpected legacy request')),
      );
      expect(Config.client?.code, 'ACME');
      expect(Config.session?.username, 'employee');
      expect(Config.user?.name, 'Employee');
      expect(Config.license?.license, 'license');
      expect(Config.serverTimezone, '+08:00');
      expect(Config.showDisabledMenu, false);
      expect(Config.switchAccount, true);
      expect(Config.isManager, true);
      final home = module.buildHome() as LegacyTheme;
      expect(home.child, isA<HomePage>());
      expect(Config.verificationType, VerificationType.PIN);

      module.clearSessionContext();
      expect(Config.session, isNull);
      expect(Config.user, isNull);
      expect(Config.license, isNull);
    },
  );

  for (final invalid in ['company', 'session', 'username']) {
    test(
      'handoff rejects missing or mismatched $invalid before installing Home',
      () async {
        await preferences.setString(switch (invalid) {
          'company' => 'isClient',
          'session' => 'isLogin',
          _ => 'username',
        }, invalid == 'username' ? 'someone-else' : '0');
        await expectLater(
          module.installBusinessContext(_snapshot()),
          throwsStateError,
        );
        expect(Config.session, isNull);
        expect(Config.user, isNull);
      },
    );
  }

  for (final interruption in ['clear', 'dispose', 'new session']) {
    test('$interruption cancels an unfinished handoff', () async {
      final pending = module.installBusinessContext(_snapshot());
      final assertion = expectLater(pending, throwsStateError);
      switch (interruption) {
        case 'clear':
          module.clearSessionContext();
        case 'dispose':
          module.dispose();
        case 'new session':
          auth.tenantApi.sessionStore.beginSession();
      }
      await assertion;
      expect(Config.user, isNull);
      expect(Config.session, isNull);
    });
  }

  test('disposal releases only the callbacks owned by this handoff', () {
    module.dispose();
    expect(Config.authProvider, isNull);
    expect(Config.verifyLocalPin, isNull);
    expect(Config.openAccounts, isNull);
    expect(Config.onLegacySessionExpired, isNull);
    expect(Config.restartApp, isNull);
  });
}
