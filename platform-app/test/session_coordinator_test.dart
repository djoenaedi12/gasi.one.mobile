import 'dart:async';
import 'dart:io';

import 'package:epeoplecare/config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione/app/app_dependencies.dart';
import 'package:gasione/app/session/session_coordinator.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';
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

final class _Api extends ApiClient {
  _Api(TokenStorage storage) : super(tokenStorage: storage, enableRetry: false);

  bool failBusinessRefresh = false;
  bool malformedLegacyUser = false;
  int businessUserFailures = 0;
  ApiException? businessUserError;
  Completer<void>? businessUserStarted;
  Completer<void>? businessUserGate;

  @override
  Future<Map<String, dynamic>> postForm(
    String path, {
    required Map<String, Object?> data,
    Map<String, Object?>? headers,
    dynamic cancelToken,
    bool authenticated = true,
    Set<int> acceptedStatusCodes = const {},
  }) async {
    if (path.startsWith('https://directory.test/')) {
      return {'access_token': 'directory-token'};
    }
    if (path.endsWith('/oauth/token')) {
      final username = data['username'] as String;
      return {
        'access_token': '$username-access',
        'refresh_token': '$username-refresh',
        'token_type': 'bearer',
        'scope': 'mobile',
        'jti': '$username-session',
        'username': username,
        'device_token': 'trusted-device',
      };
    }
    throw StateError('Unexpected POST form $path');
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    dynamic cancelToken,
    bool authenticated = true,
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
  }) async {
    if (path.endsWith('/api/v1/client/getbycode/OTHER')) {
      return {'success': true, 'data': _otherCompany};
    }
    if (path.endsWith('/get-appearance-setting')) {
      return {'success': true, 'data': null};
    }
    if (path.endsWith('/oauth/user')) {
      expect(queryParameters ?? const {}, isEmpty);
      expect(authenticated, isTrue);
      final username = switch (await sessionStore.readAccessToken()) {
        'employee-access' || 'token' => 'employee',
        'second-access' => 'second',
        _ => throw StateError('Unexpected current-user session'),
      };
      final started = businessUserStarted;
      if (started != null && !started.isCompleted) started.complete();
      await businessUserGate?.future;
      if (businessUserError case final error?) throw error;
      if (failBusinessRefresh || businessUserFailures > 0) {
        if (businessUserFailures > 0) businessUserFailures--;
        throw const ApiException(ApiExceptionType.timeout);
      }
      return {
        'success': true,
        'data': {
          'id': 7,
          'username': username,
          'name': username == 'employee' ? 'Employee' : 'Second Employee',
          if (malformedLegacyUser) 'password': 0,
          'device_id': 'device',
          'employee': {
            'id': 77,
            'name': username == 'employee' ? 'Employee' : 'Second Employee',
            'code': username == 'employee' ? 'E77' : 'E88',
          },
          'roles': <Object?>[],
          'login_failure': 0,
          'enabled': true,
        },
      };
    }
    if (path.endsWith('/api/v1/license')) {
      return {
        'success': true,
        'data': {
          'license': 'license',
          'expiry_date': '2030-01-01',
          'modules': ['attendance'],
          'company_code': 'ACME',
          'host_name': 'tenant.test',
        },
      };
    }
    if (path.endsWith('/api/v1/employee/isManager')) {
      return {'success': true, 'data': true};
    }
    if (path.endsWith('/api/v1/parameter/get')) {
      final value = switch (queryParameters?['name']) {
        'TIMEZONE' => '+07:00',
        'SHOW_DISABLED_MENU' => '1',
        'SWITCH_ACCOUNT' => '1',
        _ => null,
      };
      return {
        'success': true,
        'data': value == null ? null : {'value': value},
      };
    }
    throw StateError('Unexpected GET $path');
  }

  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, Object?>? data,
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    dynamic cancelToken,
    dynamic onSendProgress,
    bool authenticated = true,
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
    int? sessionVersion,
  }) async => {'success': true, 'data': null};
}

const _selectedCompany = <String, Object>{
  'isClient': '1',
  'code': 'ACME',
  'name': 'Acme',
  'url': 'https://tenant.test',
  'client_id': 'client',
  'client_secret': 'secret',
};

const _otherCompany = <String, Object>{
  'code': 'OTHER',
  'name': 'Other',
  'url': 'https://other.test',
  'client_id': 'other-client',
  'client_secret': 'other-secret',
};

Map<String, Object> _activeSession({bool withSecondAccount = false}) => {
  ..._selectedCompany,
  'isLogin': '1',
  'username': 'employee',
  'access_token': 'employee-access',
  'refresh_token': 'employee-refresh',
  'token_type': 'bearer',
  'scope': 'mobile',
  'jti': 'employee-session',
  'device_token': 'trusted-device',
  'auth.verification.ACME;employee': 'PIN',
  'accounts': <String>['ACME;employee', if (withSecondAccount) 'OTHER;second'],
  'auth.group.id': 'group-1',
  'auth.group.members': <String>[
    'ACME;employee',
    if (withSecondAccount) 'OTHER;second',
  ],
  'auth.group.active': 'ACME;employee',
  for (final entry in const {
    'isLogin': '1',
    'username': 'employee',
    'access_token': 'employee-access',
    'refresh_token': 'employee-refresh',
    'token_type': 'bearer',
    'scope': 'mobile',
    'jti': 'employee-session',
    'device_token': 'trusted-device',
  }.entries)
    'ACME;employee${entry.key}': entry.value,
  if (withSecondAccount) ...{
    for (final entry in _otherCompany.entries) 'OTHER${entry.key}': entry.value,
    'OTHERisClient': '1',
    for (final entry in const {
      'isLogin': '1',
      'username': 'second',
      'access_token': 'second-access',
      'refresh_token': 'second-refresh',
      'token_type': 'bearer',
      'scope': 'mobile',
      'jti': 'second-session',
      'device_token': 'trusted-device',
    }.entries)
      'OTHER;second${entry.key}': entry.value,
  },
};

final class _Notifications extends Fake implements NotificationService {
  @override
  Stream<NotificationInteraction> get interactions => const Stream.empty();

  @override
  NotificationInteraction? getInitialInteraction() => null;

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();

  @override
  Future<String?> getToken() async => null;

  @override
  Future<void> dispose() async {}
}

final class _Harness {
  _Harness({
    required this.coordinator,
    required this.dependencies,
    required this.preferences,
    required this.api,
    required this.errors,
    required this.logoDirectory,
  });

  final SessionCoordinator coordinator;
  final AppDependencies dependencies;
  final SecurePreferences preferences;
  final _Api api;
  final List<String> errors;
  final Directory logoDirectory;

  static Future<_Harness> create(Map<String, Object> initial) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues(initial);
    final preferences = await SecurePreferences.open();
    final logoDirectory = Directory.systemTemp.createTempSync(
      'session-coordinator-',
    );
    late _Api api;
    final dependencies = AppDependencies(
      runtime: _runtime,
      preferences: preferences,
      notifications: _Notifications(),
      authDirectory: const AuthDirectoryConfiguration(
        baseUrl: 'https://directory.test',
        clientId: 'directory-client',
        clientSecret: 'directory-secret',
        username: 'mobile',
        password: 'directory-password',
      ),
      createAuthApi: (tokens, refresh) => api = _Api(tokens),
      authLogoDirectory: () async => logoDirectory.path,
    );
    final errors = <String>[];
    final coordinator = SessionCoordinator.create(
      dependencies: dependencies,
      language: 'en',
      restartApp: () {},
      onAuthenticated: (_, _) async {},
      onSessionInvalidated: () {},
      onError: (operation, _, _) => errors.add(operation),
    );
    final harness = _Harness(
      coordinator: coordinator,
      dependencies: dependencies,
      preferences: preferences,
      api: api,
      errors: errors,
      logoDirectory: logoDirectory,
    );
    addTearDown(harness.dispose);
    return harness;
  }

  Future<void> dispose() async {
    coordinator.dispose();
    await dependencies.dispose();
    if (logoDirectory.existsSync()) logoDirectory.deleteSync(recursive: true);
  }
}

Future<void> _waitForLegacyHandoff(SessionCoordinator coordinator) async {
  if (coordinator.state.legacyBridge != LegacyBridgePhase.installing) return;
  final completed = Completer<void>();
  void onChanged() {
    if (coordinator.state.legacyBridge != LegacyBridgePhase.installing &&
        !completed.isCompleted) {
      completed.complete();
    }
  }

  coordinator.stateListenable.addListener(onChanged);
  try {
    await completed.future;
  } finally {
    coordinator.stateListenable.removeListener(onChanged);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final statusCode in [401, 403]) {
    test('startup HTTP $statusCode requires a fresh login', () async {
      final harness = await _Harness.create(_activeSession());
      harness.api.businessUserError = ApiException(
        ApiExceptionType.badResponse,
        statusCode: statusCode,
      );

      expect(await harness.coordinator.restore(), AuthStatus.loginRequired);
      expect(harness.coordinator.state.phase, SessionPhase.loginRequired);
      expect(
        harness.coordinator.state.legacyBridge,
        LegacyBridgePhase.detached,
      );
      expect(harness.coordinator.businessContext.activeContext, isNull);
      expect(harness.coordinator.auth.hasActiveSession, isFalse);
      expect(harness.preferences.getString('isLogin'), '0');
      expect(harness.preferences.getString('access_token'), isNull);
      expect(harness.preferences.getString('refresh_token'), isNull);
      expect(harness.preferences.getString('code'), 'ACME');
      expect(harness.preferences.getStringList('accounts'), ['ACME;employee']);
      expect(await harness.coordinator.restore(), AuthStatus.loginRequired);

      harness.api.businessUserError = null;
      final result = await harness.coordinator.signIn(
        username: 'employee',
        password: 'secret',
      );
      expect(result, isA<Success<AuthSignInOutcome>>());
      expect(harness.coordinator.isBusinessReady, isTrue);
      await _waitForLegacyHandoff(harness.coordinator);
    });
  }

  test('login commits only after business context is installed', () async {
    final timezoneKey =
        'business_context.parameter:ACME:${Uri.encodeComponent('https://tenant.test')}:TIMEZONE';
    final harness = await _Harness.create({
      ..._selectedCompany,
      'auth.skipped.ACME;employee': true,
      timezoneKey: '+09:00',
    });

    expect(await harness.coordinator.restore(), AuthStatus.loginRequired);
    final result = await harness.coordinator.signIn(
      username: 'employee',
      password: 'secret',
    );

    expect(
      result,
      isA<Success<AuthSignInOutcome>>().having(
        (success) => (success.data as AuthSessionReady).nextStatus,
        'status',
        AuthStatus.authenticated,
      ),
    );
    expect(harness.coordinator.state.phase, SessionPhase.authenticated);
    await _waitForLegacyHandoff(harness.coordinator);
    expect(harness.coordinator.state.legacyBridge, LegacyBridgePhase.ready);
    expect(
      harness.coordinator.businessContext.current?.user.username,
      'employee',
    );
    expect(harness.preferences.getString('isLogin'), '1');
    expect(
      harness.preferences.getString('ACME;employeeaccess_token'),
      'employee-access',
    );
    expect(harness.preferences.getString('auth.group.active'), 'ACME;employee');
    expect(
      harness.coordinator.businessContext.current?.serverTimezone,
      '+07:00',
    );
    expect(harness.preferences.getString(timezoneKey), '+07:00');
  });

  test('legacy handoff failure leaves the primary session usable', () async {
    final harness = await _Harness.create({
      ..._selectedCompany,
      'auth.skipped.ACME;employee': true,
    });
    expect(await harness.coordinator.restore(), AuthStatus.loginRequired);
    harness.api.malformedLegacyUser = true;
    final readiness = <(bool, LegacyBridgePhase)>[];
    harness.coordinator.stateListenable.addListener(() {
      readiness.add((
        harness.coordinator.isBusinessReady,
        harness.coordinator.state.legacyBridge,
      ));
    });

    final result = await harness.coordinator.signIn(
      username: 'employee',
      password: 'secret',
    );

    expect(result, isA<Success<AuthSignInOutcome>>());
    expect(harness.coordinator.isBusinessReady, isTrue);
    expect(harness.coordinator.canOpenLegacyPages, isFalse);
    expect(readiness, contains((true, LegacyBridgePhase.installing)));
    await _waitForLegacyHandoff(harness.coordinator);
    expect(
      harness.coordinator.state.legacyBridge,
      LegacyBridgePhase.unavailable,
    );
    expect(Config.user, isNull);
    expect(harness.errors, ['legacy_session_handoff']);

    harness.api.malformedLegacyUser = false;
    final started = Completer<void>();
    final gate = Completer<void>();
    harness.api.businessUserStarted = started;
    harness.api.businessUserGate = gate;
    final recovery = harness.coordinator.recoverLegacyBridge();
    await started.future;
    expect(
      harness.coordinator.state.legacyBridge,
      LegacyBridgePhase.recovering,
    );
    expect(harness.coordinator.isBusinessReady, isTrue);
    expect(harness.coordinator.canOpenLegacyPages, isFalse);
    gate.complete();
    await recovery;

    expect(harness.coordinator.canOpenLegacyPages, isTrue);
    expect(Config.user?.username, 'employee');
  });

  test('failed add account restores the active account and context', () async {
    final harness = await _Harness.create({
      ..._activeSession(),
      'auth.skipped.OTHER;second': true,
    });
    expect(
      await harness.coordinator.restore(),
      AuthStatus.verificationRequired,
    );
    harness.coordinator.acceptAuthStatus(AuthStatus.authenticated);

    final addAccount = harness.coordinator.beginAddAccount();
    expect(await addAccount.selectCompany('OTHER'), isA<Success<void>>());
    harness.api.businessUserFailures = 1;
    final result = await addAccount.signIn(
      username: 'second',
      password: 'secret',
    );

    expect(result, isA<FailureResult<AuthSignInOutcome>>());
    expect(harness.api.businessUserFailures, 0);
    expect(harness.coordinator.state.phase, SessionPhase.authenticated);
    await _waitForLegacyHandoff(harness.coordinator);
    expect(harness.coordinator.state.legacyBridge, LegacyBridgePhase.ready);
    expect(harness.preferences.getString('code'), 'ACME');
    expect(harness.preferences.getString('username'), 'employee');
    expect(harness.preferences.getString('access_token'), 'employee-access');
    expect(
      harness.coordinator.businessContext.current?.user.username,
      'employee',
    );
    expect(harness.preferences.getString('OTHER;secondaccess_token'), isNull);
    expect(harness.preferences.getString('auth.group.active'), 'ACME;employee');
  });

  test(
    'failed switch account restores the previous session and context',
    () async {
      final harness = await _Harness.create(
        _activeSession(withSecondAccount: true),
      );
      expect(
        await harness.coordinator.restore(),
        AuthStatus.verificationRequired,
      );
      harness.coordinator.acceptAuthStatus(AuthStatus.authenticated);

      harness.api.businessUserFailures = 1;
      final result = await harness.coordinator.switchAccount(
        const AccountKey('OTHER', 'second'),
      );

      expect(result, isA<FailureResult<AuthStatus>>());
      expect(harness.coordinator.state.phase, SessionPhase.authenticated);
      await _waitForLegacyHandoff(harness.coordinator);
      expect(harness.coordinator.state.legacyBridge, LegacyBridgePhase.ready);
      expect(harness.preferences.getString('code'), 'ACME');
      expect(harness.preferences.getString('username'), 'employee');
      expect(harness.preferences.getString('access_token'), 'employee-access');
      expect(
        harness.coordinator.businessContext.current?.user.username,
        'employee',
      );
      expect(
        harness.preferences.getString('auth.group.active'),
        'ACME;employee',
      );
      expect(harness.preferences.getStringList('auth.group.members'), [
        'ACME;employee',
        'OTHER;second',
      ]);
    },
  );

  test('account switch hides context until the new tenant is ready', () async {
    final harness = await _Harness.create(
      _activeSession(withSecondAccount: true),
    );
    expect(
      await harness.coordinator.restore(),
      AuthStatus.verificationRequired,
    );
    harness.coordinator.acceptAuthStatus(AuthStatus.authenticated);
    final started = Completer<void>();
    final gate = Completer<void>();
    harness.api.businessUserStarted = started;
    harness.api.businessUserGate = gate;

    final switching = harness.coordinator.switchAccount(
      const AccountKey('OTHER', 'second'),
    );
    await started.future;

    expect(harness.coordinator.businessContext.activeContext, isNull);
    expect(harness.coordinator.isBusinessReady, isFalse);
    expect(
      harness.coordinator.state.legacyBridge,
      LegacyBridgePhase.installing,
    );
    gate.complete();
    final result = await switching;

    expect(result, isA<Success<AuthStatus>>());
    expect(harness.coordinator.isBusinessReady, isTrue);
    await _waitForLegacyHandoff(harness.coordinator);
    expect(harness.coordinator.canOpenLegacyPages, isTrue);
    expect(
      harness.coordinator.businessContext.activeContext?.company.code,
      'OTHER',
    );
    expect(
      harness.coordinator.businessContext.activeContext?.username,
      'second',
    );
  });

  test(
    'failed legacy recovery keeps the primary session authenticated',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({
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
      final preferences = await SecurePreferences.open();
      late _Api api;
      final dependencies = AppDependencies(
        runtime: _runtime,
        preferences: preferences,
        notifications: _Notifications(),
        createAuthApi: (tokens, refresh) => api = _Api(tokens),
      );
      final errors = <String>[];
      final coordinator = SessionCoordinator.create(
        dependencies: dependencies,
        language: 'en',
        restartApp: () {},
        onAuthenticated: (_, _) async {},
        onSessionInvalidated: () {},
        onError: (operation, _, _) => errors.add(operation),
      );
      addTearDown(() async {
        coordinator.dispose();
        await dependencies.dispose();
      });

      expect(await coordinator.restore(), AuthStatus.loginRequired);
      coordinator.acceptAuthStatus(AuthStatus.authenticated);
      final installedContext = coordinator.businessContext.current;
      expect(coordinator.state.phase, SessionPhase.authenticated);
      await _waitForLegacyHandoff(coordinator);
      expect(coordinator.state.legacyBridge, LegacyBridgePhase.ready);

      api.failBusinessRefresh = true;
      expect(coordinator.stateListenable.value.isAuthenticated, isTrue);
      // The callback is the only authority exposed to legacy code.
      final callback = Config.onLegacySessionExpired;
      expect(callback, isNotNull);
      await callback!();

      expect(coordinator.state.phase, SessionPhase.authenticated);
      expect(coordinator.state.legacyBridge, LegacyBridgePhase.unavailable);
      expect(coordinator.businessContext.current, same(installedContext));
      expect(coordinator.auth.hasActiveSession, isTrue);
      expect(preferences.getString('access_token'), 'token');
      expect(errors, ['legacy_session_recovery']);
    },
  );
}
