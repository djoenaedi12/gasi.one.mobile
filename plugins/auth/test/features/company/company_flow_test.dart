import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _company = <String, Object>{
  'id': 7,
  'version': 2,
  'code': 'ACME',
  'name': 'Acme',
  'url': 'https://tenant.test/epc',
  'image': '',
  'client_id': 'tenant-client',
  'client_secret': 'tenant-secret',
};
const _appearance = <String, Object>{
  'app_name': 'Acme App',
  'app_logo': 'company.png',
  'color_mobile': '#123456',
  'accent_color_mobile': '#ffffff',
  'sidebar_elevation': 2,
  'navbar_border': true,
};

ResponseBody _json(Object? data, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

ResponseBody _envelope(Object? data) => _json({'success': true, 'data': data});

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final Future<ResponseBody> Function(RequestOptions, String) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = await requestStream?.fold<List<int>>(
      [],
      (all, chunk) => all..addAll(chunk),
    );
    return handler(options, bytes == null ? '' : utf8.decode(bytes));
  }

  @override
  void close({bool force = false}) {}
}

class _Harness {
  _Harness(this.preferences, this.directory);
  final SecurePreferences preferences;
  final Directory directory;
  late final AuthSession session;
  final requests = <RequestOptions>[];
  final bodies = <String>[];
  static final logo = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);

  static Future<_Harness> create({
    Map<String, Object> initial = const {},
    Map<String, Object?> company = _company,
    Map<String, Object?>? appearance = _appearance,
    Future<ResponseBody?> Function(RequestOptions)? intercept,
    SecurePreferences Function(SecurePreferences)? decoratePreferences,
  }) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues(initial);
    final prefs = await SecurePreferences.open();
    final dir = Directory.systemTemp.createTempSync('gasi-company-');
    final fixture = _Harness(prefs, dir);
    final dio = Dio();
    dio.httpClientAdapter = _Adapter((options, body) async {
      fixture.requests.add(options);
      fixture.bodies.add(body);
      final overridden = await intercept?.call(options);
      if (overridden != null) return overridden;
      final path = options.uri.path;
      if (path.endsWith('/oauth/token')) {
        return _json({'access_token': 'directory-only-token'});
      }
      if (path.contains('/getbycode/')) return _envelope(company);
      if (path.endsWith('/get-appearance-setting')) {
        return _envelope(appearance);
      }
      if (path.endsWith('/get-appearance-setting/image')) {
        return ResponseBody.fromBytes(
          logo,
          200,
          headers: {
            Headers.contentTypeHeader: ['image/png'],
          },
        );
      }
      throw StateError('Unexpected fixture request');
    });
    fixture.session = AuthSession(
      createApi: (tokens, refresh) => ApiClient(
        dio: dio,
        tokenStorage: tokens,
        enableRetry: false,
        enableLogging: false,
      ),
      directory: const AuthDirectoryConfiguration(
        baseUrl: 'https://directory.test/ewf-base',
        clientId: 'directory-client',
        clientSecret: 'directory-secret',
        username: 'mobile',
        password: 'fixture&+=password',
      ),
      runtime: const AppRuntime(
        info: AppInfo(
          appName: 'GASI',
          packageName: 'test.gasi',
          version: '1.2.3',
          buildNumber: '4',
        ),
        deviceId: 'installed-device',
        security: DeviceSecurity(unsafeDevice: false, signatureValid: true),
      ),
      preferences: decoratePreferences?.call(prefs) ?? prefs,
      language: () => prefs.getString('language') ?? 'id',
      logoDirectory: () async => dir.path,
    );
    addTearDown(() {
      fixture.session.dispose();
      dir.deleteSync(recursive: true);
    });
    return fixture;
  }
}

class _FailedCommit extends Fake implements SecurePreferences {
  _FailedCommit(this.delegate);
  final SecurePreferences delegate;
  @override
  Object? get(String key) => delegate.get(key);
  @override
  String? getString(String key) => delegate.getString(key);
  @override
  Future<bool> setString(String key, String value) async {
    final result = await delegate.setString(key, value);
    return key == 'isClient' && value == '1' ? false : result;
  }

  @override
  Future<bool> setInt(String key, int value) => delegate.setInt(key, value);
  @override
  Future<bool> setBool(String key, bool value) => delegate.setBool(key, value);
  @override
  List<String>? getStringList(String key) => delegate.getStringList(key);
  @override
  Future<bool> setStringList(String key, List<String> value) =>
      delegate.setStringList(key, value);
  @override
  Future<bool> remove(String key) => delegate.remove(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('selects company with form OAuth, isolated token, branding and installed keys', () async {
    String encode(String value) =>
        base64.encode(utf8.encode(value)).split('').reversed.join();
    final fixture = await _Harness.create(
      initial: {
        'access_token': 'old-user',
        'isLogin': '1',
        'fcmToken': 'old-fcm',
        'accounts': <String>['OLD;user'],
        'OLD;useraccess_token': 'saved-user',
        'verificationType': 'PIN',
      },
      company: {
        ..._company,
        for (final key in ['url', 'client_id', 'client_secret'])
          key: encode(_company[key]! as String),
      },
    );
    expect(await fixture.session.selectCompany(' acme '), isA<Success<void>>());
    expect(fixture.requests, hasLength(4));
    final oauth = fixture.requests.first;
    expect(oauth.uri.toString(), 'https://directory.test/ewf-base/oauth/token');
    expect(oauth.contentType, Headers.formUrlEncodedContentType);
    expect(
      oauth.headers['Authorization'],
      'Basic ${base64.encode(utf8.encode('directory-client:directory-secret'))}',
    );
    expect(Uri.splitQueryString(fixture.bodies.first), {
      'grant_type': 'password',
      'username': 'mobile',
      'password': 'fixture&+=password',
    });
    expect(
      fixture.requests[1].headers['Authorization'],
      'Bearer directory-only-token',
    );
    expect(fixture.requests[1].headers['DeviceId'], 'installed-device');
    expect(fixture.requests[1].headers['Version'], '1.2.3');
    expect(fixture.requests[1].headers['Accept-Language'], 'id');
    for (final request in fixture.requests.skip(2)) {
      expect(request.uri.host, 'tenant.test');
      expect(request.uri.path, startsWith('/epc/'));
      expect(request.headers['Authorization'], isNull);
    }
    final prefs = fixture.preferences;
    expect(prefs.getString('isClient'), '1');
    expect(prefs.getString('url'), _company['url']);
    expect(prefs.getString('client_secret'), 'tenant-secret');
    expect(prefs.getInt('id'), 7);
    expect(prefs.getString('app_name'), 'Acme App');
    expect(prefs.getInt('sidebar_elevation'), 2);
    expect(prefs.getBool('navbar_border'), isTrue);
    expect(prefs.getString('access_token'), isNull);
    expect(prefs.getString('isLogin'), isNull);
    expect(prefs.getString('fcmToken'), isNull);
    expect(prefs.getString('OLD;useraccess_token'), 'saved-user');
    expect(prefs.getStringList('accounts'), ['OLD;user']);
    expect(prefs.getString('verificationType'), 'PIN');
    expect(
      prefs.getKeys().map(prefs.get),
      isNot(contains('directory-only-token')),
    );
    expect(
      await File('${fixture.directory.path}/logo.jpg').readAsBytes(),
      _Harness.logo,
    );
  });

  test('encodes company code as one path segment', () async {
    final fixture = await _Harness.create(
      company: {..._company, 'code': 'ACME/01'},
    );
    expect(
      await fixture.session.selectCompany('acme/01'),
      isA<Success<void>>(),
    );
    expect(fixture.requests[1].uri.pathSegments.last, 'ACME/01');
    expect(fixture.requests[1].uri.toString(), contains('ACME%2F01'));
  });

  test(
    'business failure leaves the previous company and session intact',
    () async {
      final fixture = await _Harness.create(
        initial: {'isClient': '1', 'code': 'OLD', 'access_token': 'old-user'},
        intercept: (request) async => request.uri.path.contains('/getbycode/')
            ? _json({'success': false, 'message': 'Company not found'})
            : null,
      );
      final result = await fixture.session.selectCompany('acme');
      expect(result, isA<FailureResult<void>>());
      expect(
        (result as FailureResult<void>).failure.message,
        'Company not found',
      );
      expect(fixture.preferences.getString('code'), 'OLD');
      expect(fixture.preferences.getString('access_token'), 'old-user');
      expect(fixture.requests, hasLength(2));
    },
  );

  test('error_description envelope is read before attempting to parse company data', () async {
    final fixture = await _Harness.create(
      intercept: (request) async => request.uri.path.contains('/getbycode/')
          ? _json({
              'success': false,
              'data': null,
              'error_description': 'Company unavailable',
            })
          : null,
    );
    final result = await fixture.session.selectCompany('acme');
    expect(
      (result as FailureResult<void>).failure.message,
      'Company unavailable',
    );
    expect(fixture.preferences.getString('isClient'), isNull);
  });

  test(
    'failed preference commit is reported and cannot mark company as ready',
    () async {
      final fixture = await _Harness.create(
        decoratePreferences: _FailedCommit.new,
      );
      final result = await fixture.session.selectCompany('acme');
      expect((result as FailureResult<void>).failure, isA<UnknownFailure>());
      expect(fixture.preferences.getString('isClient'), '0');
      final reopened = await SecurePreferences.open();
      expect(reopened.getString('isClient'), '0');
    },
  );

  test(
    'directory rejection never refreshes or clears the tenant user session',
    () async {
      final fixture = await _Harness.create(
        initial: {'access_token': 'tenant-user'},
        intercept: (_) async =>
            _json({'error_description': 'Rejected'}, status: 401),
      );
      final result = await fixture.session.selectCompany('acme');
      expect(
        (result as FailureResult<void>).failure,
        isA<UnauthorizedFailure>(),
      );
      expect(fixture.requests, hasLength(1));
      expect(fixture.preferences.getString('access_token'), 'tenant-user');
    },
  );

  test('missing company data is a not-found failure', () async {
    final fixture = await _Harness.create(
      intercept: (request) async =>
          request.uri.path.contains('/getbycode/') ? _envelope(null) : null,
    );
    final result = await fixture.session.selectCompany('acme');
    expect((result as FailureResult<void>).failure, isA<NotFoundFailure>());
    expect(fixture.preferences.getString('isClient'), isNull);
  });

  test(
    'malformed credentials and branding fail before persisting selection',
    () async {
      for (final malformedCompany in [true, false]) {
        final fixture = await _Harness.create(
          company: {..._company, if (malformedCompany) 'client_secret': 42},
          appearance: {
            ..._appearance,
            if (!malformedCompany) 'navbar_border': 'invalid',
          },
        );
        final result = await fixture.session.selectCompany('acme');
        expect(
          (result as FailureResult<void>).failure,
          isA<InvalidResponseFailure>(),
        );
        expect(fixture.preferences.getString('isClient'), isNull);
      }
    },
  );

  test('missing appearance clears old branding and stale logo', () async {
    final fixture = await _Harness.create(
      initial: {'app_name': 'Old App', 'app_logo': 'old.png'},
      appearance: null,
    );
    final file = File('${fixture.directory.path}/logo.jpg');
    await file.writeAsString('old-logo');
    expect(await fixture.session.selectCompany('acme'), isA<Success<void>>());
    expect(fixture.preferences.getString('app_name'), isNull);
    expect(fixture.preferences.getString('app_logo'), isNull);
    expect(await file.exists(), isFalse);
    expect(fixture.requests, hasLength(3));
  });

  test(
    'unavailable optional branding does not block company selection',
    () async {
      final fixture = await _Harness.create(
        initial: {'app_name': 'Old App', 'app_logo': 'old.png'},
        intercept: (request) async =>
            request.uri.path.endsWith('/get-appearance-setting')
            ? _json({'message': 'Unavailable'}, status: 503)
            : null,
      );
      final file = File('${fixture.directory.path}/logo.jpg');
      await file.writeAsString('old-logo');

      expect(await fixture.session.selectCompany('acme'), isA<Success<void>>());
      expect(fixture.preferences.getString('code'), 'ACME');
      expect(fixture.preferences.getString('app_name'), isNull);
      expect(fixture.preferences.getString('app_logo'), isNull);
      expect(await file.exists(), isFalse);
      expect(fixture.requests, hasLength(3));
    },
  );

  test(
    'restores and repairs old tenant URL before remaining session restore',
    () async {
      final fixture = await _Harness.create(
        initial: {
          ..._company,
          'isClient': '1',
          'url': 'https://old.test/ewf-client',
          'isLogin': '1',
          'access_token': 'existing-user',
          'app_name': 'Installed App',
        },
      );
      final first = fixture.session.restore();
      expect(identical(first, fixture.session.restore()), isTrue);
      expect(await first, AuthStatus.authenticated);
      expect(fixture.preferences.getString('url'), _company['url']);
      expect(fixture.preferences.getString('access_token'), 'existing-user');
      expect(fixture.preferences.getString('app_name'), 'Installed App');
      expect(fixture.requests, hasLength(2));
    },
  );

  test('clear company keeps saved accounts and device verification', () async {
    final fixture = await _Harness.create(
      initial: {
        ..._company,
        ..._sessionFixture,
        'accounts': <String>['ACME;user'],
        'ACME;useraccess_token': 'saved-user',
        'verificationType': 'PIN',
        'pin': '123456',
        'deviceId': 'installed-device',
      },
    );
    expect(await fixture.session.clearCompany(), isA<Success<void>>());
    expect(fixture.preferences.getString('isClient'), '0');
    expect(fixture.preferences.getString('code'), isNull);
    expect(fixture.preferences.getString('client_secret'), isNull);
    expect(fixture.preferences.getString('access_token'), isNull);
    expect(
      fixture.preferences.getString('ACME;useraccess_token'),
      'saved-user',
    );
    expect(fixture.preferences.getString('verificationType'), 'PIN');
    expect(fixture.preferences.getString('deviceId'), 'installed-device');
    expect(fixture.requests, isEmpty);
  });

  test(
    'duplicate submit is blocked and disposal prevents a late company commit',
    () async {
      final requested = Completer<void>();
      final response = Completer<ResponseBody>();
      final fixture = await _Harness.create(
        intercept: (request) async {
          if (!request.uri.path.contains('/getbycode/')) return null;
          requested.complete();
          return response.future;
        },
      );
      final pending = fixture.session.selectCompany('acme');
      await requested.future;
      final duplicate = await fixture.session.selectCompany('other');
      expect(
        (duplicate as FailureResult<void>).failure,
        isA<ConflictFailure>(),
      );
      fixture.session.dispose();
      response.complete(_envelope(_company));
      final result = await pending;
      expect((result as FailureResult<void>).failure, isA<CancelledFailure>());
      expect(fixture.preferences.getString('isClient'), isNull);
    },
  );
}

const _sessionFixture = <String, Object>{
  'isClient': '1',
  'isLogin': '1',
  'access_token': 'user',
};
