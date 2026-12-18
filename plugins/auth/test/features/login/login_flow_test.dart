import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _installedCompany = <String, Object>{
  'isClient': '1',
  'code': 'ACME',
  'name': 'Acme',
  'url': 'https://tenant.test/epc',
  'client_id': 'tenant-client',
  'client_secret': 'tenant-secret',
};

const _sessionResponse = <String, Object>{
  'access_token': 'user-access',
  'refresh_token': 'user-refresh',
  'token_type': 'bearer',
  'scope': 'mobile',
  'jti': 'session-id',
  'username': 'employee',
  'device_token': 'trusted-device',
};

ResponseBody _json(Object data, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

final class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions, String) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = await requestStream?.fold<List<int>>(
      <int>[],
      (all, chunk) => all..addAll(chunk),
    );
    return handler(options, utf8.decode(bytes ?? const []));
  }

  @override
  void close({bool force = false}) {}
}

final class _Fixture {
  _Fixture(
    this.session,
    this.preferences,
    this.requests,
    this.bodies,
    this.onAuthenticated,
  );

  final AuthSession session;
  final Future<void> Function(BuildContext, AuthStatus) onAuthenticated;
  final SharedPreferences preferences;
  final List<RequestOptions> requests;
  final List<String> bodies;
  late final Future<Result<AuthStatus>> Function() _prepare;

  AuthProvider prepared(AuthProvider delegate) => _PreparedProvider(
    delegate: delegate,
    session: session,
    prepare: _prepare,
  );

  AuthProvider get auth => prepared(session);

  static Future<_Fixture> create({
    Map<String, Object> initial = _installedCompany,
    Future<ResponseBody> Function(RequestOptions, String)? handle,
    Future<Result<AuthStatus>> Function()? prepare,
    bool mfa = false,
    Future<void> Function(BuildContext, AuthStatus)? onAuthenticated,
  }) async {
    SharedPreferences.setMockInitialValues(initial);
    FlutterSecureStorage.setMockInitialValues({});
    final directory = Directory.systemTemp.createTempSync('prehome-fixture-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final preferences = await SharedPreferences.getInstance();
    final requests = <RequestOptions>[];
    final bodies = <String>[];
    final dio = Dio();
    dio.httpClientAdapter = _Adapter((options, body) async {
      requests.add(options);
      bodies.add(body);
      if (mfa && options.uri.path.endsWith('/oauth/token')) {
        return _json({
          'message': 'MFA_REQUIRED',
          'success': true,
          'data': {
            'transaction_id': 'tx-1',
            'receiver': 'e***@mail.test',
            'otp_expiry': 120,
          },
        }, status: 409);
      }
      if (handle != null) return handle(options, body);
      if (options.uri.path.endsWith('/oauth/logout')) {
        return _json({'success': true});
      }
      return _json(_sessionResponse);
    });
    final session = AuthSession(
      createApi: (tokens, refresh) => ApiClient(
        dio: dio,
        tokenStorage: tokens,
        enableRetry: false,
        enableLogging: false,
      ),
      directory: const AuthDirectoryConfiguration(
        baseUrl: 'https://directory.test',
        clientId: 'directory',
        clientSecret: 'directory-secret',
        username: 'mobile',
        password: 'directory-password',
      ),
      runtime: const AppRuntime(
        info: AppInfo(
          appName: 'GASI',
          packageName: 'test.gasi',
          version: '1.2.3',
          buildNumber: '4',
        ),
        deviceId: 'device-id',
        security: DeviceSecurity(unsafeDevice: false, signatureValid: true),
      ),
      preferences: preferences,
      language: () => 'en',
      logoDirectory: () async => directory.path,
    );
    addTearDown(session.dispose);
    final fixture = _Fixture(
      session,
      preferences,
      requests,
      bodies,
      onAuthenticated ?? (_, _) async {},
    );
    fixture._prepare =
        prepare ?? () async => const Success(AuthStatus.authenticated);
    return fixture;
  }
}

final class _PreparedProvider implements AuthProvider {
  const _PreparedProvider({
    required this.delegate,
    required this.session,
    required this.prepare,
  });
  final AuthProvider delegate;
  final AuthSession session;
  final Future<Result<AuthStatus>> Function() prepare;

  Future<Result<AuthStatus>> _finish() async {
    final result = await prepare();
    if (result is Success<AuthStatus>) {
      await session.commitPreparedSession();
    } else {
      await session.rollbackPreparedSession();
    }
    return result;
  }

  @override
  Future<AuthStatus> restore() => delegate.restore();
  @override
  Future<Result<void>> selectCompany(String code) =>
      delegate.selectCompany(code);
  @override
  Future<Result<void>> clearCompany() => delegate.clearCompany();
  @override
  Future<Result<AuthSignInOutcome>> signIn({
    required String username,
    required String password,
  }) async {
    final result = await delegate.signIn(
      username: username,
      password: password,
    );
    if (result case Success<AuthSignInOutcome>(:final data)) {
      if (data is AuthMfaRequired) return result;
      final prepared = await _finish();
      return switch (prepared) {
        Success<AuthStatus>(:final data) => Success(AuthSessionReady(data)),
        FailureResult<AuthStatus>(:final failure) => FailureResult(failure),
      };
    }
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
    if (result is FailureResult<AuthSessionReady>) return result;
    final prepared = await _finish();
    return switch (prepared) {
      Success<AuthStatus>(:final data) => Success(AuthSessionReady(data)),
      FailureResult<AuthStatus>(:final failure) => FailureResult(failure),
    };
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

const _otherCompany = <String, Object>{
  'code': 'OTHER',
  'name': 'Other company',
  'url': 'https://other.test/epc',
  'client_id': 'other-client',
  'client_secret': 'other-secret',
};
Map<String, Object> get _activeSource => {
  ..._installedCompany,
  ..._sessionResponse,
  'isLogin': '1',
  'accounts': <String>['ACME;employee'],
  'verificationType': 'PIN',
  'pin': '123456',
  for (final entry in _sessionResponse.entries)
    'ACME;employee${entry.key}': entry.value,
};
Future<ResponseBody> _addBackend(RequestOptions request, String body) async {
  if (request.uri.host == 'directory.test') {
    if (request.uri.path.endsWith('/oauth/token')) {
      return _json({'access_token': 'directory-only'});
    }
    return _json({'success': true, 'data': _otherCompany});
  }
  if (request.uri.path.endsWith('/get-appearance-setting')) {
    return _json({'success': true, 'data': null});
  }
  return _json({
    ..._sessionResponse,
    'username': 'second',
    'access_token': 'second-access',
    'refresh_token': 'second-refresh',
  });
}

Future<void> _openAdd(WidgetTester tester, _Fixture fixture) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: AppLoading.init(),
      theme: AppTheme.light(),
      localizationsDelegates: const [
        AuthLocalizations.delegate,
        AppLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('id')],
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => AuthAddAccountPage(
                session: fixture.session,
                beginAddAccount: () =>
                    fixture.prepared(fixture.session.beginAddAccount()),
                onAuthenticated: fixture.onAuthenticated,
                onLanguageChanged: (_, _) async {},
              ),
            ),
          ),
          child: const Text('Open Add'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open Add'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField), 'OTHER');
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'missing installed verification requires password before creating a new PIN',
    (tester) async {
      final fixture = await _Fixture.create(
        initial: {
          ..._installedCompany,
          'username': 'employee',
          'isLogin': '1',
          'access_token': 'user-access',
        },
      );
      var handoffs = 0;
      await tester.pumpWidget(
        MaterialApp(
          builder: AppLoading.init(),
          localizationsDelegates: const [
            AuthLocalizations.delegate,
            AppLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('id')],
          home: AuthPage(
            session: fixture.session,
            auth: fixture.auth,
            status: AuthStatus.verificationRequired,
            onLanguageChanged: (_, _) async {},
            onAuthenticated: (_, _) async {
              handoffs++;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Verification type'), findsOneWidget);
      await tester.tap(find.text('PIN'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(AppDialog), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        true,
      );
      expect(handoffs, 0);
      await tester.tap(find.widgetWithText(AppButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AppDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'public auth page completes MFA and keeps the shared API alive after navigation',
    (tester) async {
      final fixture = await _Fixture.create(mfa: true);
      var handoffs = 0;
      await tester.pumpWidget(
        MaterialApp(
          builder: AppLoading.init(),
          localizationsDelegates: const [
            AuthLocalizations.delegate,
            AppLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('id')],
          home: AuthPage(
            session: fixture.session,
            auth: fixture.auth,
            onLanguageChanged: (_, _) async {},
            onAuthenticated: (context, status) async {
              expect(status, AuthStatus.authenticated);
              handoffs++;
              Navigator.of(context).pushAndRemoveUntil<void>(
                MaterialPageRoute(
                  builder: (_) => const Scaffold(body: Text('Home reached')),
                ),
                (_) => false,
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'employee');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Verify your email'), findsOneWidget);
      expect(handoffs, 0);
      await tester.enterText(find.byType(TextFormField), '123456');
      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();
      expect(find.text('Home reached'), findsOneWidget);
      expect(find.byType(AuthPage), findsNothing);
      expect(handoffs, 1);
      final protectedRequest = fixture.session.tenantApi.getJson(
        'https://tenant.test/protected',
      );
      await tester.pumpAndSettle();
      await protectedRequest;
      expect(
        fixture.requests.last.headers['Authorization'],
        'Bearer user-access',
      );
      expect(tester.takeException(), isNull);
    },
  );
  test(
    'successful login commits one installed session and account copy',
    () async {
      late SharedPreferences observed;
      final fixture = await _Fixture.create(
        initial: {
          ..._installedCompany,
          'username': 'employee',
          'device_token': 'old-trusted-device',
        },
        prepare: () async {
          expect(observed.getString('isLogin'), '1');
          expect(observed.getString('access_token'), 'user-access');
          return const Success(AuthStatus.authenticated);
        },
      );
      observed = fixture.preferences;

      final result = await fixture.auth.signIn(
        username: ' employee ',
        password: 'p&+=word',
      );

      expect(
        (result as Success<AuthSignInOutcome>).data,
        isA<AuthSessionReady>().having(
          (outcome) => outcome.nextStatus,
          'next status',
          AuthStatus.authenticated,
        ),
      );
      expect(fixture.preferences.getString('isLogin'), '1');
      expect(fixture.preferences.getString('username'), 'employee');
      expect(
        fixture.preferences.getString('ACME;employeeaccess_token'),
        'user-access',
      );
      expect(fixture.preferences.getStringList('accounts'), ['ACME;employee']);
      expect(fixture.requests.single.uri.path, '/epc/oauth/token');
      expect(
        fixture.requests.single.headers['X-Device-Token'],
        'old-trusted-device',
      );
      expect(
        fixture.requests.single.headers['Authorization'],
        startsWith('Basic '),
      );
      expect(
        fixture.requests.single.headers['Authorization'],
        isNot(contains('user-access')),
      );
      expect(fixture.bodies.single, contains('username=employee'));
      expect(fixture.bodies.single, contains('password=p%26%2B%3Dword'));
    },
  );

  test('MFA challenge never creates a user session', () async {
    final fixture = await _Fixture.create(
      handle: (_, _) async => _json({
        'message': 'MFA_REQUIRED',
        'data': {
          'transaction_id': 'tx-1',
          'receiver': 'e***@mail.test',
          'otp_expiry': '120',
        },
      }, status: 409),
    );

    final result = await fixture.auth.signIn(
      username: 'employee',
      password: 'secret',
    );

    expect(
      (result as Success<AuthSignInOutcome>).data,
      isA<AuthMfaRequired>()
          .having((value) => value.transactionId, 'transaction', 'tx-1')
          .having((value) => value.expiresInSeconds, 'expiry', 120),
    );
    expect(fixture.preferences.getString('isLogin'), isNot('1'));
    expect(fixture.preferences.getString('access_token'), isNull);
  });

  test(
    'OTP verification commits the session through the shared flow',
    () async {
      final fixture = await _Fixture.create(
        mfa: true,
        handle: (request, body) async {
          expect(request.uri.path, '/epc/oauth/verify-otp');
          expect(body, contains('transaction_id=tx-1'));
          expect(body, contains('otp=123456'));
          expect(request.headers['Authorization'], startsWith('Basic '));
          return _json(_sessionResponse);
        },
      );

      await fixture.auth.signIn(username: 'employee', password: 'secret');

      final result = await fixture.auth.verifyOtp(
        transactionId: 'tx-1',
        otp: '123456',
      );

      expect(
        (result as Success<AuthSessionReady>).data.nextStatus,
        AuthStatus.authenticated,
      );
      expect(fixture.preferences.getString('isLogin'), '1');
      expect(fixture.preferences.getString('access_token'), 'user-access');
      expect(
        fixture.preferences.getString('ACME;employeeaccess_token'),
        'user-access',
      );
    },
  );

  test('invalid OTP is typed and does not create a session', () async {
    final fixture = await _Fixture.create(
      mfa: true,
      handle: (_, _) async => _json({'message': 'OTP_INVALID'}, status: 400),
    );

    await fixture.auth.signIn(username: 'employee', password: 'secret');

    final result = await fixture.auth.verifyOtp(
      transactionId: 'tx-1',
      otp: '000000',
    );

    expect(
      (result as FailureResult<AuthSessionReady>).failure.code,
      'OTP_INVALID',
    );
    expect(fixture.preferences.getString('access_token'), isNull);
  });

  test('OTP preparation failure rolls back the exchanged session', () async {
    final fixture = await _Fixture.create(
      mfa: true,
      prepare: () async =>
          const FailureResult(ValidationFailure(code: 'DEVICE_NOT_SAME')),
    );

    await fixture.auth.signIn(username: 'employee', password: 'secret');

    final result = await fixture.auth.verifyOtp(
      transactionId: 'tx-1',
      otp: '123456',
    );

    expect(
      (result as FailureResult<AuthSessionReady>).failure.code,
      'DEVICE_NOT_SAME',
    );
    expect(fixture.preferences.getString('isLogin'), '0');
    expect(fixture.preferences.getString('access_token'), isNull);
  });

  test(
    'resend and password recovery use tenant endpoints without auth',
    () async {
      final fixture = await _Fixture.create(
        mfa: true,
        handle: (request, body) async {
          if (request.uri.path.endsWith('/oauth/resend-otp')) {
            expect(body, contains('transaction_id=tx-1'));
            expect(request.headers['Authorization'], startsWith('Basic '));
            return _json({'success': true});
          }
          expect(request.uri.path, '/epc/password/forgot');
          expect(request.uri.queryParameters['username'], 'employee');
          expect(request.headers['Authorization'], isNull);
          return _json({'success': true});
        },
      );

      await fixture.auth.signIn(username: 'employee', password: 'secret');
      expect(await fixture.session.resendOtp('tx-1'), isA<Success<void>>());
      expect(
        await fixture.session.recoverPassword(' employee '),
        isA<Success<void>>(),
      );
      expect(fixture.requests, hasLength(3));
    },
  );

  test(
    'invalid credentials are typed and never expose backend wording',
    () async {
      final fixture = await _Fixture.create(
        handle: (_, _) async =>
            _json({'error_description': 'Bad credentials'}, status: 401),
      );

      final result = await fixture.auth.signIn(
        username: 'employee',
        password: 'wrong',
      );

      final failure = (result as FailureResult<AuthSignInOutcome>).failure;
      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.code, 'INVALID_CREDENTIALS');
      expect(failure.message, isNull);
      expect(fixture.preferences.getString('access_token'), isNull);
    },
  );

  test(
    'failed business-context preparation rolls back the active session',
    () async {
      final fixture = await _Fixture.create(
        prepare: () async =>
            const FailureResult(ValidationFailure(code: 'DEVICE_NOT_SAME')),
      );

      final result = await fixture.auth.signIn(
        username: 'employee',
        password: 'secret',
      );

      expect(
        (result as FailureResult<AuthSignInOutcome>).failure.code,
        'DEVICE_NOT_SAME',
      );
      expect(fixture.preferences.getString('isLogin'), '0');
      expect(fixture.preferences.getString('access_token'), isNull);
      expect(fixture.preferences.getStringList('accounts'), isNull);
    },
  );

  test(
    'logout revokes the session and retains Welcome back metadata',
    () async {
      final fixture = await _Fixture.create(
        initial: {
          ..._installedCompany,
          ..._sessionResponse,
          'isLogin': '1',
          'accounts': <String>['ACME;employee', 'OTHER;saved'],
          for (final entry in _sessionResponse.entries)
            'ACME;employee${entry.key}': entry.value,
        },
      );

      final result = await fixture.session.signOut();

      expect(result, isA<Success<void>>());
      expect(fixture.requests.single.uri.path, '/epc/oauth/logout');
      expect(
        fixture.requests.single.headers['Authorization'],
        'Bearer user-access',
      );
      expect(fixture.preferences.getString('isLogin'), '0');
      expect(fixture.preferences.getString('access_token'), isNull);
      expect(fixture.preferences.getStringList('accounts'), [
        'ACME;employee',
        'OTHER;saved',
      ]);
      expect(
        fixture.preferences.getString('ACME;employeeaccess_token'),
        isNull,
      );
      expect(fixture.preferences.getString('code'), 'ACME');
    },
  );

  test(
    'restore skips legacy context when no installed session exists',
    () async {
      final fixture = await _Fixture.create();
      expect(await fixture.session.restore(), AuthStatus.loginRequired);
    },
  );
  test(
    'late password response after session clear cannot restore credentials',
    () async {
      final started = Completer<void>();
      final response = Completer<ResponseBody>();
      final fixture = await _Fixture.create(
        handle: (_, _) {
          started.complete();
          return response.future;
        },
      );
      final signingIn = fixture.auth.signIn(
        username: 'employee',
        password: 'secret',
      );
      await started.future;
      await fixture.session.clearSession();
      response.complete(_json(_sessionResponse));
      expect(await signingIn, isA<FailureResult<AuthSignInOutcome>>());
      expect(fixture.preferences.getString('isLogin'), '0');
      expect(fixture.preferences.getString('access_token'), isNull);
    },
  );
  testWidgets(
    'cancel Add account leaves the active tenant and credential intact',
    (tester) async {
      final fixture = await _Fixture.create(
        initial: _activeSource,
        handle: _addBackend,
      );
      await _openAdd(tester, fixture);
      expect(find.text('Other company'), findsOneWidget);
      expect(fixture.preferences.getString('code'), 'ACME');
      expect(fixture.preferences.getString('access_token'), 'user-access');
      await tester.ensureVisible(find.text('Cancel'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(fixture.preferences.getString('username'), 'employee');
      expect(fixture.preferences.getString('code'), 'ACME');
      expect(fixture.preferences.getStringList('accounts'), ['ACME;employee']);
    },
  );

  test(
    'Add commits a second tenant only after login and inherits verification',
    () async {
      final fixture = await _Fixture.create(
        initial: _activeSource,
        handle: _addBackend,
      );
      final staged = fixture.prepared(fixture.session.beginAddAccount());
      expect(await staged.selectCompany('OTHER'), isA<Success<void>>());
      expect(fixture.preferences.getString('code'), 'ACME');
      final result = await staged.signIn(
        username: 'second',
        password: 'secret',
      );
      expect(result, isA<Success<AuthSignInOutcome>>());
      expect(fixture.preferences.getString('code'), 'OTHER');
      expect(fixture.preferences.getString('access_token'), 'second-access');
      expect(
        fixture.preferences.getString('ACME;employeeaccess_token'),
        'user-access',
      );
      expect(fixture.preferences.getStringList('auth.group.members'), [
        'ACME;employee',
        'OTHER;second',
      ]);
      expect(
        await const FlutterSecureStorage().read(key: 'auth.pin.OTHER;second'),
        '123456',
      );
      expect(
        await const FlutterSecureStorage().read(key: 'auth.pin.ACME;employee'),
        '123456',
      );
    },
  );

  for (final failSecond in [false, true]) {
    test(
      'group logout completes only after every tenant revocation: failSecond=$failSecond',
      () async {
        final fixture = await _Fixture.create(
          initial: {
            ..._activeSource,
            'accounts': <String>['ACME;employee', 'OTHER;saved'],
            'auth.group.members': <String>['ACME;employee', 'OTHER;saved'],
            'auth.group.active': 'ACME;employee',
            for (final entry in _otherCompany.entries)
              'OTHER${entry.key}': entry.value,
            'OTHER;savedaccess_token': 'other-access',
          },
          handle: (request, _) async {
            expect(request.uri.path, '/epc/oauth/logout');
            if (request.uri.host == 'other.test' && failSecond) {
              return _json({'success': false}, status: 503);
            }
            return _json({'success': true});
          },
        );
        final result = await fixture.session.signOut();
        expect(fixture.requests, hasLength(2));
        expect(
          fixture.requests.map((request) => request.headers['Authorization']),
          ['Bearer user-access', 'Bearer other-access'],
        );
        expect(fixture.preferences.getStringList('accounts'), [
          'ACME;employee',
          'OTHER;saved',
        ]);
        if (failSecond) {
          expect(result, isA<FailureResult<void>>());
          expect(
            fixture.preferences.getStringList('auth.group.members'),
            hasLength(2),
          );
        } else {
          expect(result, isA<Success<void>>());
          expect(
            fixture.preferences.getStringList('auth.group.members'),
            isNull,
          );
          expect(fixture.preferences.getString('access_token'), isNull);
          expect(
            fixture.preferences.getString('OTHER;savedaccess_token'),
            isNull,
          );
        }
      },
    );
  }
}
