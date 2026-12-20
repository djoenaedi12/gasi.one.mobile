import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../helpers/memory_token_storage.dart';

void main() {
  test('403 diagnostics capture response metadata without exposing the bearer token', () async {
    final tokens = MemoryTokenStorage()
      ..accessToken = 'fixture-access-token'
      ..refreshToken = 'fixture-refresh-token';
    final dio = Dio(BaseOptions(baseUrl: 'https://tenant.test'));
    dio.httpClientAdapter = _CallbackAdapter((options) async {
      return ResponseBody.fromString(
        jsonEncode({'code': 'ACCESS_DENIED', 'error': 'insufficient_scope'}),
        403,
        headers: {
          Headers.contentTypeHeader: ['application/json; charset=utf-8'],
          'x-request-id': ['request-123'],
          'www-authenticate': ['Bearer error="insufficient_scope"'],
        },
      );
    });
    var refreshCalls = 0;
    final client = ApiClient(
      dio: dio,
      tokenStorage: tokens,
      refreshTokens: (_) async {
        refreshCalls++;
        return (accessToken: 'new-token', refreshToken: 'new-refresh');
      },
      enableRetry: false,
    );
    addTearDown(client.close);

    await expectLater(
      client.getJson('/oauth/user'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'status', 403)
            .having((error) => error.code, 'API code', 'ACCESS_DENIED')
            .having((error) => error.responseInfo, 'response diagnostics', (
              bearerAttached: true,
              contentType: 'application/json',
              requestId: 'request-123',
              oauthError: 'insufficient_scope',
            )),
      ),
    );
    expect(refreshCalls, 0);
    expect(tokens.accessToken, 'fixture-access-token');
  });

  test(
    'PUT forwards query parameters, metadata headers, and bearer token',
    () async {
      final tokens = MemoryTokenStorage()..accessToken = 'active-access';
      late RequestOptions observed;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _CallbackAdapter((options) async {
        observed = options;
        return _jsonResponse({'success': true}, 200);
      });
      final client = ApiClient(
        dio: dio,
        tokenStorage: tokens,
        enableRetry: false,
        enableLogging: false,
      );
      addTearDown(client.close);

      await client.putJson(
        '/api/v1/user/set-device-id',
        queryParameters: {'deviceId': 'device-1'},
        headers: {'Device': 'android/test', 'Accept-Language': 'id'},
      );

      expect(observed.queryParameters, {'deviceId': 'device-1'});
      expect(observed.headers['Device'], 'android/test');
      expect(observed.headers['Accept-Language'], 'id');
      expect(observed.headers['Authorization'], 'Bearer active-access');
    },
  );

  test('session-bound PUT is rejected before using a newer session', () async {
    final tokens = MemoryTokenStorage();
    var transportCalls = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _CallbackAdapter((options) async {
      transportCalls++;
      return _jsonResponse({'success': true}, 200);
    });
    final client = ApiClient(
      dio: dio,
      tokenStorage: tokens,
      enableRetry: false,
      enableLogging: false,
    );
    addTearDown(client.close);
    final current = client.sessionStore.beginSession();
    await client.sessionStore.saveTokens(
      version: current,
      accessToken: 'new-access',
      refreshToken: 'new-refresh',
    );

    await expectLater(
      client.putJson('/push', sessionVersion: current - 1),
      throwsA(
        isA<ApiException>().having(
          (error) => error.type,
          'type',
          ApiExceptionType.cancelled,
        ),
      ),
    );
    expect(transportCalls, 0);
  });

  test('refreshes once and replays concurrent unauthorized requests', () async {
    final tokenStorage = MemoryTokenStorage()
      ..accessToken = 'expired-access'
      ..refreshToken = 'valid-refresh';
    var protectedCalls = 0;
    var refreshCalls = 0;

    final requestDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    requestDio.httpClientAdapter = _CallbackAdapter((options) async {
      if (options.path == '/protected') {
        protectedCalls++;
        if (options.headers['Authorization'] == 'Bearer fresh-access') {
          return _jsonResponse({'value': 'ok'}, 200);
        }
        return _jsonResponse({'message': 'Token expired'}, 401);
      }
      return _jsonResponse({'message': 'Not found'}, 404);
    });

    final refreshDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    addTearDown(() => refreshDio.close(force: true));
    refreshDio.httpClientAdapter = _CallbackAdapter((options) async {
      refreshCalls++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return _jsonResponse({
        'accessToken': 'fresh-access',
        'refreshToken': 'fresh-refresh',
      }, 200);
    });

    final client = ApiClient(
      dio: requestDio,
      refreshTokens: _refresher(refreshDio),
      tokenStorage: tokenStorage,
      enableRetry: false,
      enableLogging: false,
    );
    addTearDown(client.close);

    final responses = await Future.wait([
      client.getJson('/protected', queryParameters: {'request': 1}),
      client.getJson('/protected', queryParameters: {'request': 2}),
    ]);

    expect(responses.map((item) => item['value']), everyElement('ok'));
    expect(protectedCalls, 4);
    expect(refreshCalls, 1);
    expect(tokenStorage.accessToken, 'fresh-access');
    expect(tokenStorage.refreshToken, 'fresh-refresh');
  });

  test('uses injected tenant refresh transport and ignores completion after logout', () async {
    final tokens = MemoryTokenStorage()
      ..accessToken = 'expired'
      ..refreshToken = 'installed-refresh';
    final dio = Dio(BaseOptions(baseUrl: 'https://tenant.test'));
    dio.httpClientAdapter = _CallbackAdapter(
      (options) async => _jsonResponse({'message': 'expired'}, 401),
    );
    final refresh = Completer<({String accessToken, String refreshToken})>();
    final started = Completer<void>();
    var calls = 0;
    final client = ApiClient(
      dio: dio,
      tokenStorage: tokens,
      enableRetry: false,
      enableLogging: false,
      refreshTokens: (token) {
        expect(token, 'installed-refresh');
        calls++;
        started.complete();
        return refresh.future;
      },
    );
    addTearDown(client.close);
    final pending = client.getJson('/api/v1/protected');
    final assertion = expectLater(pending, throwsA(isA<ApiException>()));
    await started.future;
    await client.sessionStore.clearTokens();
    refresh.complete((
      accessToken: 'late-access',
      refreshToken: 'late-refresh',
    ));
    await assertion;
    expect(calls, 1);
    expect(tokens.accessToken, isNull);
    expect(tokens.refreshToken, isNull);
  });

  test('converts a backend validation response into a typed failure', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _CallbackAdapter((options) async {
      return _jsonResponse({
        'message': 'Invalid product',
        'errors': [
          {
            'code': 'INVALID_PRODUCT',
            'field': 'title',
            'message': 'Title is invalid',
          },
        ],
      }, 422);
    });
    final client = ApiClient(
      dio: dio,
      tokenStorage: MemoryTokenStorage(),
      enableRetry: false,
      enableLogging: false,
    );
    addTearDown(client.close);

    final result = await guardResult(() => client.getJson('/products'));

    expect(result, isA<FailureResult<Map<String, dynamic>>>());
    final failure = (result as FailureResult<Map<String, dynamic>>).failure;
    expect(failure, isA<ValidationFailure>());
    expect(failure.message, 'Invalid product');
    expect(failure.code, 'INVALID_PRODUCT');
    expect(failure.statusCode, 422);
    expect(failure.errors.single.field, 'title');
  });

  test('does not expose an HTML error page as the failure message', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _CallbackAdapter((options) async {
      return ResponseBody.fromString(
        '<!doctype html><html><body>Not Found</body></html>',
        404,
        headers: {
          Headers.contentTypeHeader: ['text/html; charset=utf-8'],
        },
      );
    });
    final client = ApiClient(
      dio: dio,
      tokenStorage: MemoryTokenStorage(),
      enableRetry: false,
      enableLogging: false,
    );
    addTearDown(client.close);

    final result = await guardResult(() => client.getJson('/categories'));

    expect(result, isA<FailureResult<Map<String, dynamic>>>());
    final failure = (result as FailureResult<Map<String, dynamic>>).failure;
    expect(failure, isA<NotFoundFailure>());
    expect(failure.message, isNull);
  });

  test('retries an idempotent request after transient server errors', () async {
    var requestCount = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _CallbackAdapter((options) async {
      requestCount++;
      return requestCount < 3
          ? _jsonResponse({'message': 'Unavailable'}, 503)
          : _jsonResponse({'value': 'recovered'}, 200);
    });
    final client = ApiClient(
      dio: dio,
      tokenStorage: MemoryTokenStorage(),
      enableLogging: false,
    );
    addTearDown(client.close);

    final response = await client.getJson('/unstable');

    expect(response['value'], 'recovered');
    expect(requestCount, 3);
  });

  for (final cause in const [
    SocketException('Connection reset', osError: OSError('Reset', 104)),
    HttpException('Connection closed while receiving data'),
    HttpException('Socket closed before request was sent'),
    HttpException('Connection closed before response was received'),
    HttpException('Connection closed before data was received'),
    HttpException('Connection closed before full body was received'),
    HttpException('Connection reset by peer'),
    HandshakeException('Connection terminated during handshake'),
  ]) {
    test('retries an interrupted read with $cause', () async {
      var calls = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _CallbackAdapter((_) async {
        if (++calls == 1) throw cause;
        return _jsonResponse({'value': 'recovered'}, 200);
      });
      final client = ApiClient(dio: dio, tokenStorage: MemoryTokenStorage());
      addTearDown(client.close);

      expect(await client.getJson('/unstable'), {'value': 'recovered'});
      expect(calls, 2);
    });
  }

  test('retries a profile lookup when the transport message varies', () async {
    var calls = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _CallbackAdapter((options) async {
      expect(options.path, '/oauth/user');
      expect(options.queryParameters, isEmpty);
      if (++calls < 3) {
        throw const HttpException('Peer disconnected from the HTTP stream');
      }
      return _jsonResponse({'success': true}, 200);
    });
    final client = ApiClient(dio: dio, tokenStorage: MemoryTokenStorage());
    addTearDown(client.close);

    expect(await client.getJson('/oauth/user'), {'success': true});
    expect(calls, 3);
  });

  test(
    'reports a network failure after exhausting transport retries',
    () async {
      var calls = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _CallbackAdapter((_) async {
        calls++;
        throw const HttpException('Peer disconnected from the HTTP stream');
      });
      final client = ApiClient(dio: dio, tokenStorage: MemoryTokenStorage());
      addTearDown(client.close);

      await expectLater(
        client.getJson('/oauth/user'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.type,
            'type',
            ApiExceptionType.network,
          ),
        ),
      );
      expect(calls, 3);
    },
  );

  test(
    'an invalid HTTP response is not retried as a dropped connection',
    () async {
      var calls = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _CallbackAdapter((_) async {
        calls++;
        throw const HttpException('Invalid response, invalid HTTP version');
      });
      final client = ApiClient(dio: dio, tokenStorage: MemoryTokenStorage());
      addTearDown(client.close);

      await expectLater(
        client.getJson('/profile'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.type,
            'type',
            ApiExceptionType.unknown,
          ),
        ),
      );
      expect(calls, 1);
    },
  );

  test('does not retry an interrupted GET that opts out', () async {
    var calls = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _CallbackAdapter((_) async {
      calls++;
      throw const HttpException('Peer disconnected from the HTTP stream');
    });
    final client = ApiClient(dio: dio, tokenStorage: MemoryTokenStorage());
    addTearDown(client.close);

    await expectLater(
      client.getJson('/effect', retryPolicy: RequestRetryPolicy.never),
      throwsA(
        isA<ApiException>()
            .having((error) => error.type, 'type', ApiExceptionType.network)
            .having((error) => error.transportError, 'transportError', (
              type: 'unknown',
              cause: HttpException,
              osErrorCode: null,
            )),
      ),
    );
    expect(calls, 1);
  });

  test('does not retry a TLS handshake failure', () async {
    var calls = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _CallbackAdapter((_) async {
      calls++;
      throw const HandshakeException('Certificate verification failed');
    });
    final client = ApiClient(dio: dio, tokenStorage: MemoryTokenStorage());
    addTearDown(client.close);

    await expectLater(client.getJson('/profile'), throwsA(isA<ApiException>()));
    expect(calls, 1);
  });

  test(
    'does not retry a certificate failure wrapped as HttpException',
    () async {
      var calls = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _CallbackAdapter((_) async {
        calls++;
        throw const HttpException('Certificate verification failed');
      });
      final client = ApiClient(dio: dio, tokenStorage: MemoryTokenStorage());
      addTearDown(client.close);

      await expectLater(
        client.getJson('/profile'),
        throwsA(isA<ApiException>()),
      );
      expect(calls, 1);
    },
  );

  test('expires the session when the refresh token is rejected', () async {
    final tokenStorage = MemoryTokenStorage()
      ..accessToken = 'expired-access'
      ..refreshToken = 'rejected-refresh';
    var sessionExpired = false;

    final requestDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    requestDio.httpClientAdapter = _CallbackAdapter((options) async {
      return _jsonResponse({'message': 'Token expired'}, 401);
    });
    final refreshDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    addTearDown(() => refreshDio.close(force: true));
    refreshDio.httpClientAdapter = _CallbackAdapter((options) async {
      return _jsonResponse({'message': 'Refresh token expired'}, 401);
    });
    final client = ApiClient(
      dio: requestDio,
      refreshTokens: _refresher(refreshDio),
      tokenStorage: tokenStorage,
      enableRetry: false,
      enableLogging: false,
    );
    client.setSessionExpiredHandler(() {
      sessionExpired = true;
    });
    addTearDown(client.close);

    final result = await guardResult(() => client.getJson('/protected'));

    expect(result, isA<FailureResult<Map<String, dynamic>>>());
    expect(
      (result as FailureResult<Map<String, dynamic>>).failure,
      isA<UnauthorizedFailure>(),
    );
    expect(sessionExpired, isTrue);
    expect(tokenStorage.accessToken, isNull);
    expect(tokenStorage.refreshToken, isNull);
  });
  test('in-flight refresh cannot restore tokens after logout', () async {
    final storage = MemoryTokenStorage()
      ..accessToken = 'old'
      ..refreshToken = 'old';
    final started = Completer<void>();
    final response = Completer<ResponseBody>();
    var requests = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _CallbackAdapter((_) async {
      requests++;
      return _jsonResponse({'message': 'expired'}, 401);
    });
    final refresh = Dio(BaseOptions(baseUrl: 'https://example.test'));
    addTearDown(() => refresh.close(force: true));
    refresh.httpClientAdapter = _CallbackAdapter((_) {
      started.complete();
      return response.future;
    });
    final client = ApiClient(
      dio: dio,
      refreshTokens: _refresher(refresh),
      tokenStorage: storage,
      enableRetry: false,
      enableLogging: false,
    );
    addTearDown(client.close);
    final pending = guardResult(() => client.getJson('/protected'));
    await started.future;
    await client.sessionStore.clearTokens();
    response.complete(
      _jsonResponse({'accessToken': 'new', 'refreshToken': 'new'}, 200),
    );
    expect(await pending, isA<FailureResult<Map<String, dynamic>>>());
    expect(storage.accessToken, isNull);
    expect(storage.refreshToken, isNull);
    expect(requests, 1);
  });

  test('rejected old refresh cannot expire a newer login', () async {
    final storage = MemoryTokenStorage()
      ..accessToken = 'old'
      ..refreshToken = 'old';
    final started = Completer<void>();
    final response = Completer<ResponseBody>();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = _CallbackAdapter(
      (_) async => _jsonResponse({'message': 'expired'}, 401),
    );
    final refresh = Dio(BaseOptions(baseUrl: 'https://example.test'));
    addTearDown(() => refresh.close(force: true));
    refresh.httpClientAdapter = _CallbackAdapter((_) {
      started.complete();
      return response.future;
    });
    final client = ApiClient(
      dio: dio,
      refreshTokens: _refresher(refresh),
      tokenStorage: storage,
      enableRetry: false,
      enableLogging: false,
    );
    var expired = false;
    client.setSessionExpiredHandler(() => expired = true);
    addTearDown(client.close);
    final pending = guardResult(() => client.getJson('/protected'));
    await started.future;
    final version = client.sessionStore.beginSession();
    await client.sessionStore.saveTokens(
      version: version,
      accessToken: 'new-login',
      refreshToken: 'new-login',
    );
    response.complete(_jsonResponse({'message': 'rejected'}, 401));
    await pending;
    expect(expired, isFalse);
    expect(storage.accessToken, 'new-login');
  });

  test(
    '401 without a refresh strategy never guesses a backend endpoint',
    () async {
      final tokens = MemoryTokenStorage()
        ..accessToken = 'old'
        ..refreshToken = 'old';
      final paths = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _CallbackAdapter((request) async {
        paths.add(request.path);
        return _jsonResponse({'message': 'expired'}, 401);
      });
      final client = ApiClient(dio: dio, tokenStorage: tokens);
      addTearDown(client.close);
      var expirations = 0;
      client.setSessionExpiredHandler(() => expirations++);
      await expectLater(
        client.getJson('/protected'),
        throwsA(isA<ApiException>()),
      );
      expect(paths, ['/protected']);
      expect(expirations, 1);
      expect(tokens.accessToken, isNull);
    },
  );

  test(
    'transient configured refresh failure preserves the active session',
    () async {
      final tokens = MemoryTokenStorage()
        ..accessToken = 'old'
        ..refreshToken = 'old';
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _CallbackAdapter(
        (_) async => _jsonResponse({}, 401),
      );
      final client = ApiClient(
        dio: dio,
        tokenStorage: tokens,
        refreshTokens: (_) async =>
            throw const ApiException(ApiExceptionType.timeout),
      );
      addTearDown(client.close);
      var expired = false;
      client.setSessionExpiredHandler(() => expired = true);
      await expectLater(
        client.getJson('/protected'),
        throwsA(isA<ApiException>()),
      );
      expect(expired, false);
      expect(tokens.accessToken, 'old');
    },
  );

  for (final status in [400, 401, 403]) {
    test('configured refresh rejection $status expires exactly once', () async {
      final tokens = MemoryTokenStorage()
        ..accessToken = 'old'
        ..refreshToken = 'old';
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _CallbackAdapter(
        (_) async => _jsonResponse({}, 401),
      );
      final started = Completer<void>();
      final refresh = Completer<({String accessToken, String refreshToken})>();
      final client = ApiClient(
        dio: dio,
        tokenStorage: tokens,
        refreshTokens: (_) {
          if (!started.isCompleted) started.complete();
          return refresh.future;
        },
      );
      addTearDown(client.close);
      var expirations = 0;
      client.setSessionExpiredHandler(() => expirations++);
      final pending = Future.wait([
        guardResult(() => client.getJson('/one')),
        guardResult(() => client.getJson('/two')),
      ]);
      await started.future;
      // Let both unauthorized requests join the shared refresh.
      await Future<void>.delayed(Duration.zero);
      refresh.completeError(
        ApiException(ApiExceptionType.badResponse, statusCode: status),
      );
      await pending;
      expect(expirations, 1);
      expect(tokens.accessToken, isNull);
    });
  }

  for (final failureType in [
    DioExceptionType.receiveTimeout,
    DioExceptionType.badResponse,
  ]) {
    test('effectful GET is sent once after $failureType', () async {
      var calls = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _CallbackAdapter((request) async {
        calls++;
        if (failureType == DioExceptionType.receiveTimeout) {
          throw DioException(requestOptions: request, type: failureType);
        }
        return _jsonResponse({}, 503);
      });
      final client = ApiClient(dio: dio, tokenStorage: MemoryTokenStorage());
      addTearDown(client.close);
      await expectLater(
        client.getJson('/effect', retryPolicy: RequestRetryPolicy.never),
        throwsA(isA<ApiException>()),
      );
      expect(calls, 1);
    });
  }

  test(
    'storage read failure rejects the request instead of leaving it pending',
    () async {
      final client = ApiClient(
        tokenStorage: _FailingStorage(),
        enableRetry: false,
        enableLogging: false,
      );
      addTearDown(client.close);
      final result = await guardResult(() => client.getJson('/protected'))
          .timeout(const Duration(seconds: 2));
      expect(result, isA<FailureResult<Map<String, dynamic>>>());
    },
  );
}

typedef _RequestHandler = Future<ResponseBody> Function(RequestOptions options);

class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this._handler);

  final _RequestHandler _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Map<String, Object?> data, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _FailingStorage extends MemoryTokenStorage {
  @override
  Future<String?> readAccessToken() async =>
      throw StateError('Storage unavailable');
}

TokenRefresher _refresher(Dio transport) => (token) async {
  final response = await transport.post<Map<String, dynamic>>(
    '/configured-refresh',
    data: {'refreshToken': token},
  );
  return (
    accessToken: response.data!['accessToken'] as String,
    refreshToken: response.data!['refreshToken'] as String,
  );
};
