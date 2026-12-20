import 'package:gasione_core_api/gasione_core_api.dart';

enum ApiExceptionType {
  network,
  timeout,
  cancelled,
  badResponse,
  invalidResponse,
  unknown,
}

class ApiException implements Exception {
  const ApiException(
    this.type, {
    this.message,
    this.statusCode,
    this.code,
    this.errors = const [],
    this.transportError,
    this.responseInfo,
  });

  final ApiExceptionType type;
  final String? message;
  final int? statusCode;
  final String? code;
  final List<ErrorDetail> errors;
  final ({String type, Type? cause, int? osErrorCode})? transportError;

  /// Response metadata for diagnostics without exposing credentials or bodies.
  final ({
    bool bearerAttached,
    String? contentType,
    String? requestId,
    String? oauthError,
  })?
  responseInfo;

  @override
  String toString() => message ?? type.name;
}
