import 'dart:io';

import 'package:dio/dio.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_starter/src/network/api_exception.dart';

abstract final class ApiErrorMapper {
  static ApiException fromDio(DioException error) {
    final type = switch (error.type) {
      DioExceptionType.cancel => ApiExceptionType.cancelled,
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.transformTimeout => ApiExceptionType.timeout,
      DioExceptionType.connectionError => ApiExceptionType.network,
      DioExceptionType.badResponse => ApiExceptionType.badResponse,
      DioExceptionType.unknown when isConnectionFailure(error) =>
        ApiExceptionType.network,
      DioExceptionType.badCertificate ||
      DioExceptionType.unknown => ApiExceptionType.unknown,
    };
    if (type == ApiExceptionType.cancelled) {
      return const ApiException(ApiExceptionType.cancelled);
    }

    final response = error.response;
    final cause = error.error;
    return ApiException(
      type,
      message: _responseMessage(response),
      statusCode: response?.statusCode,
      code: _code(response?.data),
      errors: _errors(response?.data),
      transportError: (
        type: error.type.name,
        cause: cause?.runtimeType,
        osErrorCode: cause is SocketException ? cause.osError?.errorCode : null,
      ),
    );
  }

  // Dart can wrap socket and TLS failures in HttpException, and Dio reports
  // these as unknown. The text of an interrupted connection can vary by OS.
  static bool isConnectionFailure(DioException error) =>
      error.type == DioExceptionType.unknown &&
      switch (error.error) {
        SocketException() => true,
        TlsException(:final message) =>
          message == 'Connection terminated during handshake',
        HttpException(:final message) =>
          error.response == null && _isHttpConnectionFailure(message),
        _ => false,
      };

  static bool _isHttpConnectionFailure(String message) {
    final reason = message.trim().toLowerCase();
    if (reason == 'connection terminated during handshake') return true;
    if (reason.contains('certificate') || reason.contains('handshake')) {
      return false;
    }

    // Errors from the HTTP parser, proxy configuration, and request
    // cancellation should not be retried as transport interruptions.
    return !const [
      'invalid ',
      'failed to parse http',
      'illegal value ',
      'the content-length header',
      'chunk size ',
      'content size ',
      'unexpected response',
      'no content even though',
      'no proxies ',
      'proxy ',
      'request has been aborted',
      'the authentication challenge',
    ].any(reason.startsWith);
  }

  static String? _responseMessage(Response<dynamic>? response) {
    return _message(
      response?.data,
      contentType: response?.headers.value(Headers.contentTypeHeader),
    );
  }

  static String? _message(Object? data, {String? contentType}) {
    if (data is String) {
      return _safeText(data, contentType: contentType);
    }
    if (data is! Map) {
      return null;
    }

    for (final key in [
      'message',
      'error_description',
      'error',
      'detail',
      'title',
    ]) {
      final value = data[key];
      if (value is String) {
        final message = _safeText(value);
        if (message != null) {
          return message;
        }
      }
    }

    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      if (first is String) {
        final message = _safeText(first);
        if (message != null) {
          return message;
        }
      }
      if (first is Map) {
        final message = first['message'];
        if (message is String) {
          final safeMessage = _safeText(message);
          if (safeMessage != null) {
            return safeMessage;
          }
        }
      }
    }
    return null;
  }

  static String? _safeText(String value, {String? contentType}) {
    final text = value.trim();
    if (text.isEmpty || text.length > 500) {
      return null;
    }

    final normalizedType = contentType?.toLowerCase();
    final normalizedText = text.toLowerCase();
    final isHtml =
        normalizedType?.contains('text/html') == true ||
        normalizedText.startsWith('<!doctype html') ||
        normalizedText.startsWith('<html') ||
        normalizedText.contains('<body') ||
        normalizedText.contains('</html>');
    return isHtml ? null : text;
  }

  static String? _code(Object? data) {
    if (data is! Map) {
      return null;
    }
    final errors = _errors(data);
    final code =
        data['code'] ??
        data['errorCode'] ??
        (errors.isEmpty ? null : errors.first.code);
    return code is String && code.isNotEmpty ? code : null;
  }

  static List<ErrorDetail> _errors(Object? data) {
    if (data is! Map || data['errors'] is! List) {
      return const [];
    }

    return [
      for (final item in data['errors'] as List)
        if (item is Map) ErrorDetail.fromJson(Map<String, dynamic>.from(item)),
    ];
  }
}
