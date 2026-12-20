import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_business_context/gasione_plugin_business_context.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _runtime = AppRuntime(
  info: AppInfo(
    appName: 'GASI',
    packageName: 'test.gasi',
    version: '1.2.3',
    buildNumber: '4',
  ),
  deviceId: 'device-1',
  security: DeviceSecurity(unsafeDevice: false, signatureValid: true),
);

Map<String, Object?> get _user => {
  'id': 7,
  'username': 'employee',
  'name': 'Employee',
  'device_id': 'device-1',
  'employee': {'id': 77, 'name': 'Employee', 'code': 'E77', 'version': 8},
  'roles': [
    {
      'menus': [
        {
          'id': 10,
          'name': 'attendance',
          'title': 'Attendance',
          'url': '/module/attendance',
          'sequence': 1,
          'visible': true,
          'module': 'attendance',
          'childs': <Object?>[],
        },
      ],
      'access_rights': [
        {
          'entity': {'name': 'LeaveTransaction'},
          'action': {'name': 'Create'},
        },
      ],
    },
  ],
};

Map<String, Object?> get _license => {
  'license': 'licensed',
  'expiry_date': '2030-01-01',
  'modules': ['attendance', 'leave'],
  'company_code': 'ACME',
  'host_name': 'tenant.test',
};

final class _Api extends ApiClient {
  _Api({
    this.usersOnDevice = false,
    this.sessionMobileDeviceMissing = false,
    this.fcmGate,
    this.userGate,
    this.licenseGate,
  }) : super(enableRetry: false, enableLogging: false);

  final bool usersOnDevice;
  final bool sessionMobileDeviceMissing;
  final Completer<void>? fcmGate;
  final Completer<void>? userGate;
  final Completer<void>? licenseGate;
  final licenseRequested = Completer<void>();
  Object? userError;
  Map<String, Object?> userData = _user;
  final parameterErrors = <String, ApiException>{};
  final parameterValues = <String, String?>{
    'SESSION_MOBILE_DEVICE': 'SINGLE',
    'TIMEZONE': '+08:00',
    'SHOW_DISABLED_MENU': '0',
    'SWITCH_ACCOUNT': '1',
  };
  bool manager = true;
  ApiException? managerError;
  final requests = <String>[];
  final putSessionVersions = <int?>[];

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    bool authenticated = true,
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
  }) async {
    requests.add('GET $path ${queryParameters ?? const {}}');
    if (path.endsWith('/oauth/user')) {
      expect(queryParameters ?? const {}, isEmpty);
      expect(authenticated, isTrue);
      await userGate?.future;
      final error = userError;
      if (error != null) throw error;
      return {'success': true, 'data': userData};
    }
    if (path.endsWith('/api/v1/user')) {
      return {
        'success': true,
        'data': {
          'content': usersOnDevice ? [_user] : <Object?>[],
        },
      };
    }
    if (path.endsWith('/api/v1/license')) {
      if (!licenseRequested.isCompleted) licenseRequested.complete();
      await licenseGate?.future;
      return {'success': true, 'data': _license};
    }
    if (path.endsWith('/api/v1/employee/isManager')) {
      if (managerError case final error?) throw error;
      return {'success': true, 'data': manager};
    }
    if (path.endsWith('/api/v1/parameter/get')) {
      final name = queryParameters?['name'];
      final error = parameterErrors[name];
      if (error != null) throw error;
      if (name == 'SESSION_MOBILE_DEVICE' && sessionMobileDeviceMissing) {
        return {'success': false, 'message': 'Data not found'};
      }
      final value = parameterValues[name];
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
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    bool authenticated = true,
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
    int? sessionVersion,
  }) async {
    putSessionVersions.add(sessionVersion);
    requests.add('PUT $path ${queryParameters ?? const {}}');
    if (path.endsWith('/set-fcm')) await fcmGate?.future;
    return {'success': true, 'data': null};
  }

  @override
  void close() {}
}

final class _Push implements PushTokenProvider {
  _Push({this.current});

  final String? current;
  final controller = StreamController<String>.broadcast();

  @override
  Future<String?> getToken() async => current;

  @override
  Stream<String> get tokenRefreshes => controller.stream;
}

late SecurePreferences _preferences;

Future<BusinessContextService> _plugin({
  required _Api api,
  required _Push push,
  Map<String, Object> installed = const {},
  void Function(String)? onPushRegistered,
  String Function()? baseUrl,
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferences.setMockInitialValues(installed);
  _preferences = await SecurePreferences.open();
  final plugin = BusinessContextService(
    api: api,
    runtime: _runtime,
    notifications: push,
    preferences: _preferences,
    baseUrl: baseUrl ?? () => 'https://tenant.test/epc',
    language: () => 'en',
    onPushRegistered: onPushRegistered,
  );
  addTearDown(() async {
    await plugin.dispose();
    await push.controller.close();
  });
  return plugin;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'loads typed business context and registers the current push token',
    () async {
      final api = _Api();
      final push = _Push(current: 'push-1');
      final registered = <String>[];
      final plugin = await _plugin(
        api: api,
        push: push,
        onPushRegistered: registered.add,
      );

      final context = await plugin.load(
        username: 'employee',
        validateDevice: false,
      );
      await Future<void>.delayed(Duration.zero);

      expect(context.user.name, 'Employee');
      expect(plugin.activeContext!.employee.id, 77);
      expect(plugin.activeContext!.serverTimezone, '+08:00');
      expect(plugin.activeContext!.permits('leavetransaction', 'CREATE'), true);
      final installedContext = plugin.activeContext!;
      plugin.clear();
      expect(plugin.activeContext, isNull);
      expect(installedContext.employee.number, 'E77');
      expect(installedContext.employee.version, 8);
      expect(context.user.menus.single.path, '/module/attendance');
      expect(context.user.hasPermission('LeaveTransaction', 'Create'), isTrue);
      expect(context.license?.modules, contains('attendance'));
      expect(context.serverTimezone, '+08:00');
      expect(context.showDisabledMenu, isFalse);
      expect(context.switchAccountEnabled, isTrue);
      expect(context.isManager, isTrue);
      expect(
        api.requests.where((request) => request.contains('/set-device-id')),
        isEmpty,
      );
      expect(
        api.requests.where((request) => request.contains('/set-fcm')),
        hasLength(1),
      );
      expect(registered, ['push-1']);
      expect(api.putSessionVersions, [api.sessionStore.version]);
      final preferences = _preferences;
      expect(preferences.getString('fcmToken'), 'push-1');
    },
  );

  test(
    'a mismatched current user cannot publish or bind the session',
    () async {
      final api = _Api()..userData = {..._user, 'username': 'another-user'};
      final plugin = await _plugin(api: api, push: _Push());

      await expectLater(
        plugin.load(username: 'employee', validateDevice: true),
        throwsA(
          isA<ApiException>().having(
            (error) => error.type,
            'type',
            ApiExceptionType.invalidResponse,
          ),
        ),
      );
      expect(plugin.activeContext, isNull);
      expect(api.requests, ['GET https://tenant.test/epc/oauth/user {}']);
    },
  );

  test('unavailable optional parameters use startup defaults', () async {
    final api = _Api();
    api.parameterErrors.addAll(const {
      'TIMEZONE': ApiException(ApiExceptionType.unknown),
      'SHOW_DISABLED_MENU': ApiException(ApiExceptionType.timeout),
      'SWITCH_ACCOUNT': ApiException(
        ApiExceptionType.badResponse,
        statusCode: 503,
      ),
    });
    final plugin = await _plugin(api: api, push: _Push());

    final context = await plugin.load(
      username: 'employee',
      validateDevice: false,
    );

    expect(plugin.activeContext?.serverTimezone, '+07:00');
    expect(context.showDisabledMenu, isTrue);
    expect(context.switchAccountEnabled, isFalse);
    expect(context.isManager, isTrue);

    api.parameterErrors.remove('SWITCH_ACCOUNT');
    final refreshed = await plugin.refresh(username: 'employee');
    expect(refreshed.serverTimezone, '+07:00');
    expect(refreshed.showDisabledMenu, isTrue);
    expect(refreshed.switchAccountEnabled, isTrue);
  });

  test('a cancelled parameter request aborts context loading', () async {
    final api = _Api();
    final plugin = await _plugin(api: api, push: _Push());
    const error = ApiException(ApiExceptionType.cancelled);
    api.parameterErrors['TIMEZONE'] = error;
    await expectLater(
      plugin.load(username: 'employee', validateDevice: false),
      throwsA(same(error)),
    );
    expect(plugin.activeContext, isNull);
  });

  test('company parameters are cached, retried on cache miss, and refreshed on login', () async {
    final api = _Api();
    final plugin = await _plugin(
      api: api,
      push: _Push(),
      installed: const {'code': 'ACME'},
    );
    final initial = await plugin.load(
      username: 'employee',
      validateDevice: false,
    );
    expect(initial.serverTimezone, '+08:00');
    expect(initial.showDisabledMenu, isFalse);
    expect(initial.switchAccountEnabled, isTrue);

    api.parameterValues.addAll({
      'TIMEZONE': '+09:00',
      'SHOW_DISABLED_MENU': '1',
      'SWITCH_ACCOUNT': '0',
    });
    api.manager = false;
    api.requests.clear();
    final restored = await plugin.load(
      username: 'employee',
      validateDevice: false,
    );
    expect(restored.serverTimezone, '+08:00');
    expect(restored.showDisabledMenu, isFalse);
    expect(restored.switchAccountEnabled, isTrue);
    expect(restored.isManager, isFalse);
    expect(
      api.requests.where(
        (request) => request.contains('/api/v1/parameter/get'),
      ),
      isEmpty,
    );
    expect(
      api.requests.where(
        (request) => request.contains('/api/v1/employee/isManager'),
      ),
      hasLength(1),
    );

    final preferences = _preferences;
    final missingKey = preferences.getKeys().singleWhere(
      (key) => key.endsWith(':SHOW_DISABLED_MENU'),
    );
    await preferences.remove(missingKey);
    api.requests.clear();
    final recovered = await plugin.load(
      username: 'employee',
      validateDevice: false,
    );
    expect(recovered.showDisabledMenu, isTrue);
    expect(recovered.serverTimezone, '+08:00');
    expect(
      api.requests.where(
        (request) => request.contains('/api/v1/parameter/get'),
      ),
      [
        'GET https://tenant.test/epc/api/v1/parameter/get {name: SHOW_DISABLED_MENU}',
      ],
    );

    api.requests.clear();
    final loggedIn = await plugin.load(
      username: 'employee',
      validateDevice: false,
      refreshCompanyParameters: true,
    );
    expect(loggedIn.serverTimezone, '+09:00');
    expect(loggedIn.showDisabledMenu, isTrue);
    expect(loggedIn.switchAccountEnabled, isFalse);
    expect(
      api.requests.where(
        (request) => request.contains('/api/v1/parameter/get'),
      ),
      hasLength(3),
    );

    api.parameterErrors['TIMEZONE'] = const ApiException(
      ApiExceptionType.timeout,
    );
    api.managerError = const ApiException(ApiExceptionType.network);
    final fallback = await plugin.load(
      username: 'employee',
      validateDevice: false,
      refreshCompanyParameters: true,
    );
    expect(fallback.serverTimezone, '+09:00');
    expect(fallback.isManager, isFalse);
    api.managerError = null;
    api.manager = true;
    final next = await plugin.load(username: 'employee', validateDevice: false);
    expect(next.serverTimezone, '+09:00');
    expect(next.isManager, isTrue);
  });

  test('parameter cache is isolated between companies', () async {
    final api = _Api();
    var baseUrl = 'https://tenant.test/epc';
    final plugin = await _plugin(
      api: api,
      push: _Push(),
      installed: const {'code': 'ACME'},
      baseUrl: () => baseUrl,
    );
    await plugin.load(username: 'employee', validateDevice: false);
    final preferences = _preferences;
    await preferences.setString('code', 'OTHER');
    baseUrl = 'https://other.test/epc';
    api.parameterValues['TIMEZONE'] = '+09:00';
    final other = await plugin.load(
      username: 'employee',
      validateDevice: false,
    );
    expect(other.serverTimezone, '+09:00');

    await preferences.setString('code', 'ACME');
    baseUrl = 'https://tenant.test/epc';
    api.requests.clear();
    final original = await plugin.load(
      username: 'employee',
      validateDevice: false,
    );
    expect(original.serverTimezone, '+08:00');
    expect(
      api.requests.where(
        (request) => request.contains('/api/v1/parameter/get'),
      ),
      isEmpty,
    );
  });

  test(
    'optional parameter failure uses defaults if the session remains active',
    () async {
      final api = _Api();
      api.parameterErrors['TIMEZONE'] = const ApiException(
        ApiExceptionType.badResponse,
        statusCode: 401,
      );
      api.managerError = const ApiException(ApiExceptionType.timeout);
      final plugin = await _plugin(api: api, push: _Push());
      final context = await plugin.load(
        username: 'employee',
        validateDevice: false,
      );
      expect(context.serverTimezone, '+07:00');
      expect(context.isManager, isFalse);
      expect(plugin.activeContext, isNotNull);
      final preferences = _preferences;
      expect(
        preferences.getKeys().where((key) => key.endsWith(':TIMEZONE')),
        isEmpty,
      );
    },
  );

  test('clear invalidates an unfinished context load', () async {
    final gate = Completer<void>();
    final plugin = await _plugin(
      api: _Api(userGate: gate),
      push: _Push(),
    );
    final pending = plugin.load(username: 'employee', validateDevice: false);
    final assertion = expectLater(
      pending,
      throwsA(
        isA<ApiException>().having(
          (error) => error.type,
          'type',
          ApiExceptionType.cancelled,
        ),
      ),
    );
    plugin.clear();
    gate.complete();
    await assertion;
    expect(plugin.current, isNull);
    expect(plugin.activeContext, isNull);
  });

  test('active context retains one immutable company snapshot', () async {
    var baseUrl = 'https://tenant.test/epc';
    final plugin = await _plugin(
      api: _Api(),
      push: _Push(),
      installed: const {'code': 'ACME'},
      baseUrl: () => baseUrl,
    );
    await plugin.load(username: 'employee', validateDevice: false);
    final preferences = _preferences;

    await preferences.setString('code', 'OTHER');
    baseUrl = 'https://other.test/epc';

    expect(plugin.activeContext?.company.code, 'ACME');
    expect(plugin.activeContext?.company.baseUrl, 'https://tenant.test/epc');
  });

  test('company change invalidates an unfinished context load', () async {
    final gate = Completer<void>();
    final plugin = await _plugin(
      api: _Api(userGate: gate),
      push: _Push(),
      installed: const {'code': 'ACME'},
    );
    final pending = plugin.load(username: 'employee', validateDevice: false);
    final preferences = _preferences;
    await preferences.setString('code', 'OTHER');
    gate.complete();

    await expectLater(
      pending,
      throwsA(
        isA<ApiException>().having(
          (error) => error.type,
          'type',
          ApiExceptionType.cancelled,
        ),
      ),
    );
    expect(plugin.activeContext, isNull);
  });

  test('failed refresh preserves the installed business context', () async {
    final api = _Api();
    final plugin = await _plugin(api: api, push: _Push());
    final installed = await plugin.load(
      username: 'employee',
      validateDevice: false,
    );
    final active = plugin.activeContext;
    api.userError = const ApiException(ApiExceptionType.timeout);

    await expectLater(
      plugin.refresh(username: 'employee'),
      throwsA(isA<ApiException>()),
    );

    expect(plugin.current, same(installed));
    expect(plugin.activeContext?.sessionId, active?.sessionId);
  });

  test('single-device mismatch is a typed validation failure', () async {
    final api = _Api(usersOnDevice: true);
    final plugin = await _plugin(api: api, push: _Push());

    await expectLater(
      plugin.load(username: 'employee', validateDevice: true),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'status', 422)
            .having((error) => error.code, 'code', 'DEVICE_NOT_SAME'),
      ),
    );
    expect(
      api.requests.where((request) => request.contains('/set-device-id')),
      isEmpty,
    );
  });

  test(
    'device policy errors are handled before loading optional parameters',
    () async {
      const failure = ApiException(ApiExceptionType.network);
      final api = _Api()..parameterErrors['SESSION_MOBILE_DEVICE'] = failure;
      final plugin = await _plugin(api: api, push: _Push());

      await expectLater(
        plugin.load(username: 'employee', validateDevice: true),
        throwsA(same(failure)),
      );
      expect(
        api.requests.where((request) => request.contains('/set-device-id')),
        isEmpty,
      );
    },
  );

  test(
    'missing single-device parameter uses the default policy and still binds',
    () async {
      final api = _Api(sessionMobileDeviceMissing: true);
      final plugin = await _plugin(api: api, push: _Push());

      final context = await plugin.load(
        username: 'employee',
        validateDevice: true,
      );

      expect(context.user.username, 'employee');
      expect(
        api.requests.where((request) => request.contains('/set-device-id')),
        hasLength(1),
      );
    },
  );

  test(
    'installed license cache is retained without a remote license call',
    () async {
      final api = _Api();
      final plugin = await _plugin(
        api: api,
        push: _Push(),
        installed: const {
          'license': 'cached',
          'expiry_date': '2029-01-01',
          'modules': 'attendance;payroll;',
          'company_code': 'ACME',
          'host_name': 'cached.test',
        },
      );

      final context = await plugin.load(
        username: 'employee',
        validateDevice: false,
      );

      expect(context.license?.value, 'cached');
      expect(context.license?.modules, ['attendance', 'payroll']);
      expect(
        api.requests.where((request) => request.contains('/api/v1/license')),
        isEmpty,
      );
    },
  );

  test(
    'fetched license is stored and reused after preferences reload',
    () async {
      final api = _Api();
      final plugin = await _plugin(api: api, push: _Push());
      await plugin.load(username: 'employee', validateDevice: false);
      plugin.clear();

      final preferences = await SecurePreferences.open();
      expect(preferences.getString('license'), 'licensed');
      expect(preferences.getString('expiry_date'), '2030-01-01');
      expect(preferences.getString('modules'), 'attendance;leave;');
      expect(preferences.getString('company_code'), 'ACME');
      expect(preferences.getString('host_name'), 'tenant.test');

      final restored = await plugin.load(
        username: 'employee',
        validateDevice: false,
      );
      expect(restored.license?.modules, ['attendance', 'leave']);
      expect(
        api.requests.where((request) => request.contains('/api/v1/license')),
        hasLength(1),
      );
    },
  );

  test('license response from an obsolete company is not stored', () async {
    final gate = Completer<void>();
    final api = _Api(licenseGate: gate);
    final plugin = await _plugin(
      api: api,
      push: _Push(),
      installed: const {'code': 'ACME'},
    );
    final pending = plugin.load(username: 'employee', validateDevice: false);
    final assertion = expectLater(
      pending,
      throwsA(
        isA<ApiException>().having(
          (error) => error.type,
          'type',
          ApiExceptionType.cancelled,
        ),
      ),
    );
    await api.licenseRequested.future;
    final preferences = _preferences;
    await preferences.setString('code', 'OTHER');
    gate.complete();

    await assertion;
    final reopened = await SecurePreferences.open();
    expect(reopened.containsKey('license'), isFalse);
    expect(reopened.containsKey('company_code'), isFalse);
  });

  test(
    'refresh tokens are registered only while a context is active',
    () async {
      final api = _Api();
      final push = _Push();
      final plugin = await _plugin(api: api, push: push);
      plugin.start();
      push.controller.add('before-context');
      await Future<void>.delayed(Duration.zero);
      await plugin.load(username: 'employee', validateDevice: false);
      push.controller.add('after-context');
      await Future<void>.delayed(Duration.zero);

      expect(
        api.requests.any((request) => request.contains('before-context')),
        isFalse,
      );
      expect(
        api.requests.any((request) => request.contains('after-context')),
        isTrue,
      );
    },
  );

  test('an in-flight registration cannot update a cleared context', () async {
    final gate = Completer<void>();
    final api = _Api(fcmGate: gate);
    final registered = <String>[];
    final plugin = await _plugin(
      api: api,
      push: _Push(current: 'stale-token'),
      onPushRegistered: registered.add,
    );
    await plugin.load(username: 'employee', validateDevice: false);
    await Future<void>.delayed(Duration.zero);
    plugin.clear();
    gate.complete();
    await Future<void>.delayed(Duration.zero);

    final preferences = _preferences;
    expect(preferences.getString('fcmToken'), isNull);
    expect(registered, isEmpty);
  });
}
