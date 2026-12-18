import 'dart:convert';

import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../company/data/models/company_data.dart';
import '../../domain/login_notice.dart';
import '../models/auth_session_data.dart';
import '../models/login_exchange.dart';

final class LoginRemoteDataSource {
  LoginRemoteDataSource({
    required this._api,
    required this._runtime,
    required this._device,
    required this._language,
  });

  final ApiClient _api;
  final AppRuntime _runtime;
  final String _device;
  final String Function() _language;

  Future<LoginExchange> signIn({
    required CompanyData company,
    required String username,
    required String password,
    required String deviceToken,
  }) async {
    final response = await _api.postForm(
      '${company.baseUrl}/oauth/token',
      data: {
        'grant_type': 'password',
        'username': username,
        'password': password,
      },
      headers: {
        ..._headers,
        'Authorization':
            'Basic ${base64Encode(utf8.encode('${company.clientId}:${company.clientSecret}'))}',
        'X-Device-Token': deviceToken,
      },
      authenticated: false,
      acceptedStatusCodes: const {409},
    );
    if (response['message'] == 'MFA_REQUIRED') {
      final data = response['data'];
      if (data is! Map) {
        throw const ApiException(ApiExceptionType.invalidResponse);
      }
      final transactionId = data['transaction_id'];
      final receiver = data['receiver'];
      if (transactionId is! String ||
          transactionId.isEmpty ||
          receiver is! String ||
          receiver.isEmpty) {
        throw const ApiException(ApiExceptionType.invalidResponse);
      }
      return LoginMfaChallenge(
        transactionId: transactionId,
        receiver: receiver,
        expiresInSeconds: _seconds(data['otp_expiry']),
      );
    }
    if (response.containsKey('message') &&
        !response.containsKey('access_token')) {
      throw ApiException(
        ApiExceptionType.badResponse,
        statusCode: 409,
        message: response['message'] is String
            ? response['message'] as String
            : null,
      );
    }
    return LoginSession(AuthSessionData.fromJson(response));
  }

  Future<AuthSessionData> verifyOtp({
    required CompanyData company,
    required String transactionId,
    required String otp,
  }) async {
    final response = await _api.postForm(
      '${company.baseUrl}/oauth/verify-otp',
      data: {'transaction_id': transactionId, 'otp': otp},
      headers: {..._headers, 'Authorization': _basicAuthorization(company)},
      authenticated: false,
    );
    if (response.containsKey('message') &&
        !response.containsKey('access_token')) {
      throw ApiException(
        ApiExceptionType.badResponse,
        statusCode: 400,
        code: response['message'] is String
            ? response['message'] as String
            : null,
      );
    }
    return AuthSessionData.fromJson(response);
  }

  Future<LoginMfaChallenge?> resendOtp({
    required CompanyData company,
    required String transactionId,
  }) async {
    final response = await _api.postForm(
      '${company.baseUrl}/oauth/resend-otp',
      data: {'transaction_id': transactionId},
      headers: {..._headers, 'Authorization': _basicAuthorization(company)},
      authenticated: false,
      acceptedStatusCodes: const {409},
    );
    _ensureSuccess(response);
    final data = response['data'];
    if (data is! Map) return null;
    final transaction = data['transaction_id'];
    final receiver = data['receiver'];
    if (transaction is! String || receiver is! String) return null;
    return LoginMfaChallenge(
      transactionId: transaction,
      receiver: receiver,
      expiresInSeconds: _seconds(data['otp_expiry']),
    );
  }

  Future<void> recoverPassword({
    required CompanyData company,
    required String username,
  }) async {
    final response = await _api.getJson(
      '${company.baseUrl}/password/forgot',
      retryPolicy: RequestRetryPolicy.never,
      queryParameters: {'username': username},
      headers: _headers,
      authenticated: false,
    );
    _ensureSuccess(response);
  }

  Future<void> signOut({
    required CompanyData company,
    required String accessToken,
  }) async {
    final response = await _api.postJson(
      '${company.baseUrl}/oauth/logout',
      headers: {..._headers, 'Authorization': 'Bearer $accessToken'},
      authenticated: false,
    );
    if (response['success'] != true) {
      throw ApiException(
        ApiExceptionType.invalidResponse,
        message: response['message'] is String
            ? response['message'] as String
            : null,
      );
    }
  }

  Future<LoginNotice?> notice(CompanyData company) async {
    final response = await _api.getJson(
      '${company.baseUrl}/api/v1/system/announcement',
      queryParameters: const {'page': 0, 'size': -1},
      headers: _headers,
      authenticated: false,
    );
    if (response['success'] != true) return null;
    final data = response['data'];
    if (data is! Map || data['content'] is! List) {
      throw const ApiException(ApiExceptionType.invalidResponse);
    }
    final content = data['content'] as List;
    if (content.isEmpty) return null;
    final first = content.first;
    if (first is! Map) {
      throw const ApiException(ApiExceptionType.invalidResponse);
    }
    final id = first['id'];
    final version = first['version'];
    final subject = first['subject'];
    final body = first['content'];
    if (id is! int ||
        version is! int ||
        subject is! String ||
        body is! String) {
      throw const ApiException(ApiExceptionType.invalidResponse);
    }
    return LoginNotice(
      id: id,
      version: version,
      subject: subject,
      content: body,
    );
  }

  Map<String, Object?> get _headers => {
    'Device': _device,
    'DeviceId': _runtime.deviceId,
    'Version': _runtime.info.version,
    'Accept-Language': _language(),
  };

  String _basicAuthorization(CompanyData company) =>
      'Basic ${base64Encode(utf8.encode('${company.clientId}:${company.clientSecret}'))}';

  void _ensureSuccess(Map<String, dynamic> response) {
    if (response['success'] == true) return;
    throw ApiException(
      ApiExceptionType.invalidResponse,
      message: response['message'] is String
          ? response['message'] as String
          : null,
    );
  }

  int? _seconds(Object? value) => switch (value) {
    int seconds => seconds,
    num seconds => seconds.toInt(),
    String text => int.tryParse(text),
    _ => null,
  };
}
