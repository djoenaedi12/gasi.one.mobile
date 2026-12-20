import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';

Map<String, Object?> attendanceTestPage(List<Object?> rows, {int size = 10}) =>
    {
      'content': rows,
      'number': 0,
      'size': size,
      'total_elements': rows.length,
      'total_pages': rows.isEmpty ? 0 : 1,
    };

final class AttendanceTestContext implements BusinessContextProvider {
  @override
  ActiveBusinessContext? get activeContext => ActiveBusinessContext(
    company: const CompanyIdentity(
      code: 'ACME',
      baseUrl: 'https://tenant.test',
    ),
    employee: const EmployeeIdentity(id: 7, name: 'Employee', version: 2),
    username: 'employee',
    serverTimezone: '+07:00',
    isManager: true,
    permissions: const {},
    sessionId: 'one',
  );

  @override
  Stream<ActiveBusinessContext?> get contextChanges => const Stream.empty();
}

typedef AttendanceApiCall = ({
  String method,
  String path,
  Map<String, Object?> values,
});

final class AttendanceTestApi extends ApiClient {
  AttendanceTestApi({required this.respond})
    : super(enableLogging: false, enableRetry: false);
  final Object? Function(AttendanceApiCall) respond;
  final calls = <AttendanceApiCall>[];

  Future<Map<String, dynamic>> _request(
    String method,
    String path,
    Map<String, Object?> values,
  ) async {
    final call = (method: method, path: path, values: values);
    calls.add(call);
    return {'success': true, 'data': respond(call)};
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    bool authenticated = true,
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
  }) => _request('GET', path, queryParameters ?? {});

  @override
  Future<Uint8List> getBytes(
    String path, {
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    bool authenticated = true,
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
  }) async {
    final call = (
      method: 'GET_BYTES',
      path: path,
      values: queryParameters ?? <String, Object?>{},
    );
    calls.add(call);
    final data = respond(call);
    if (data is List<int> && data.isNotEmpty) return Uint8List.fromList(data);
    throw const ApiException(ApiExceptionType.invalidResponse);
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, Object?>? data,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    bool authenticated = true,
  }) => _request('POST', path, data ?? {});

  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, Object?>? data,
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    bool authenticated = true,
    int? sessionVersion,
  }) => _request('PUT', path, data ?? {});
}
