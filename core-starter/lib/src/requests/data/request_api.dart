import 'package:dio/dio.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../network/api_client.dart';
import '../../network/api_error_mapper.dart';
import '../../network/api_exception.dart';
import '../../network/request_retry_policy.dart';
import '../../result/result_guard.dart';

/// Shared transport for the installed API. Features supply endpoint and mapping.
final class RequestApi {
  RequestApi({
    required this.client,
    required this.context,
    required this.headers,
  });
  final ApiClient client;
  final BusinessContextProvider context;
  final Map<String, Object?> Function() headers;

  Future<Object?> get(
    String path, {
    Map<String, Object?> query = const {},
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
  }) => _call(
    (url, values) => client.getJson(
      url,
      queryParameters: query,
      headers: values,
      retryPolicy: retryPolicy,
    ),
    path,
  );
  Future<Object?> post(String path, Map<String, Object?> data) => _call(
    (url, values) => client.postJson(url, data: data, headers: values),
    path,
  );
  Future<Object?> put(String path, Map<String, Object?> data) => _call(
    (url, values) => client.putJson(url, data: data, headers: values),
    path,
  );
  Future<Object?> upload(String path, FormData data) => _call(
    (url, values) => client.upload(url, data: data, headers: values),
    path,
  );
  Future<List<int>> bytes(String path) async {
    final active = _requireContext();
    final data = await client.getBytes(_url(active, path), headers: headers());
    _checkSession(active);
    return data;
  }

  Future<Object?> _call(
    Future<Map<String, dynamic>> Function(String, Map<String, Object?>)
    operation,
    String path,
  ) async {
    final active = _requireContext();
    final response = await operation(_url(active, path), headers());
    _checkSession(active);
    if (response['success'] != true) {
      throw ApiErrorMapper.fromResponseBody(response);
    }
    return response['data'];
  }

  ActiveBusinessContext _requireContext() =>
      context.activeContext ??
      (throw const ApiException(ApiExceptionType.badResponse, statusCode: 401));
  void _checkSession(ActiveBusinessContext active) {
    final now = context.activeContext;
    if (now?.sessionId != active.sessionId ||
        now?.company.code != active.company.code ||
        now?.company.baseUrl != active.company.baseUrl) {
      throw const ApiException(ApiExceptionType.cancelled);
    }
  }

  String _url(ActiveBusinessContext active, String path) {
    if (!path.startsWith('/api/') ||
        path.contains('://') ||
        path.contains('..')) {
      throw ArgumentError('Expected an installed API path.');
    }
    return '${active.company.baseUrl.replaceAll(RegExp(r'/+$'), '')}$path';
  }
}

Map<String, dynamic> requestObject(Object? value) {
  if (value is! Map) throw const FormatException('Expected an object.');
  return Map<String, dynamic>.from(value);
}

List<Map<String, dynamic>> requestObjects(Object? value) {
  if (value is! List) throw const FormatException('Expected a list.');
  return value.map(requestObject).toList();
}

int requestInt(Map<String, dynamic> value, String key) {
  final item = value[key];
  if (item is! int) throw FormatException('Invalid $key.');
  return item;
}

String requestString(Map<String, dynamic> value, String key) {
  final item = value[key];
  if (item is! String) throw FormatException('Invalid $key.');
  return item;
}

String? requestShiftSubtitle(Map<String, dynamic> row) {
  final checkIn = _shiftClockTime(row['schedule_in']);
  final checkOut = _shiftClockTime(row['schedule_out']);
  if (checkIn == null && checkOut == null) return null;

  final nextDay = row['cross_day'] == true && checkOut != null;
  return '${checkIn ?? '—'} – ${checkOut ?? '—'}${nextDay ? ' (+1 day)' : ''}';
}

String? _shiftClockTime(Object? value) {
  if (value is! String) return null;
  final time = value.trim();
  final match = RegExp(r'^([01]\d|2[0-3]):[0-5]\d(?::[0-5]\d(?:\.\d+)?)?$')
      .firstMatch(time);
  return match == null ? null : time.substring(0, 5);
}

EmployeeIdentity requestEmployee(Map<String, dynamic> value) =>
    EmployeeIdentity(
      id: requestInt(value, 'id'),
      name: requestString(value, 'name'),
      number: value['code'] as String?,
    );

WorkflowNode requestWorkflowNode(Map<String, dynamic> row) => WorkflowNode(
  id: requestInt(row, 'id'),
  name: row['name'] as String? ?? '',
  editable: row['editable'] == true,
  ownerType: row['node_owner_type'] as String?,
  ownerIds: [
    for (final owner in requestObjects(row['node_owners'] ?? []))
      requestInt(owner, 'owner_id'),
  ],
  version: (row['version'] as num?)?.toInt(),
);

CustomFieldDefinition requestCustomField(
  Map<String, dynamic> row, {
  bool partial = false,
}) => CustomFieldDefinition(
  id: requestInt(row, 'id'),
  name: partial ? row['name'] as String? ?? '' : requestString(row, 'name'),
  type: partial
      ? row['custom_field_type'] as String? ?? ''
      : requestString(row, 'custom_field_type'),
  required: row['required'] == true,
  editable: row['editable'] == true,
  description: row['description'] as String?,
  defaultValue: row['default_value'] as String?,
  minLength: row['min_length'] as int?,
  maxLength: row['max_length'] as int?,
  options: [
    for (final option in requestObjects(row['custom_field_enumerations'] ?? []))
      CustomFieldOption(
        requestInt(option, 'enumeration').toString(),
        requestString(option, 'name'),
      ),
    if (row['possible_values'] is String)
      for (final value
          in (row['possible_values'] as String)
              .split(RegExp(r'\r?\n'))
              .where((s) => s.isNotEmpty))
        CustomFieldOption(value, value),
  ],
  referenceData: Map.unmodifiable(row),
);

PageResult<T> requestPage<T>(
  Object? value,
  T Function(Map<String, dynamic>) decode,
) {
  final data = requestObject(value);
  return PageResult(
    content: requestObjects(data['content']).map(decode).toList(),
    page: requestInt(data, 'number'),
    size: requestInt(data, 'size'),
    totalElements: requestInt(data, 'total_elements'),
    totalPages: requestInt(data, 'total_pages'),
  );
}

Future<Result<T>> requestResult<T>(Future<T> Function() operation) =>
    guardResult(() async {
      try {
        return await operation();
      } on FormatException {
        throw const ApiException(ApiExceptionType.invalidResponse);
      } on TypeError {
        throw const ApiException(ApiExceptionType.invalidResponse);
      }
    });
