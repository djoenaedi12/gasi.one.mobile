import 'dart:convert';
import 'dart:typed_data';

import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../../configuration/auth_directory_configuration.dart';
import '../models/company_data.dart';

class CompanyRemoteDataSource {
  CompanyRemoteDataSource({
    required this._api,
    required this._directory,
    required this._runtime,
    required this._device,
    required this._language,
  });

  final ApiClient _api;
  final AuthDirectoryConfiguration _directory;
  final AppRuntime _runtime;
  final String _device;
  final String Function() _language;

  Map<String, Object?> get _headers => {
    'Device': _device,
    'DeviceId': _runtime.deviceId,
    'Version': _runtime.info.version,
    'Accept-Language': _language(),
  };

  String _url(String base, String path) =>
      '${base.replaceAll(RegExp(r'/+$'), '')}$path';

  /// Never written into ApiClient.sessionStore or tenant preferences.
  Future<String> directoryToken() async {
    final json = await _api.postForm(
      _url(_directory.baseUrl, '/oauth/token'),
      data: {
        'grant_type': 'password',
        'username': _directory.username,
        'password': _directory.password,
      },
      headers: {
        ..._headers,
        'Authorization':
            'Basic ${base64.encode(utf8.encode('${_directory.clientId}:${_directory.clientSecret}'))}',
        'X-Device-Token': '',
      },
      authenticated: false,
    );
    final token = json['access_token'];
    if (token is! String || token.trim().isEmpty) {
      throw const ApiException(ApiExceptionType.invalidResponse);
    }
    return token;
  }

  Future<CompanyData> lookup(String code) async {
    final token = await directoryToken();
    final json = await _api.getJson(
      _url(
        _directory.baseUrl,
        '/api/v1/client/getbycode/${Uri.encodeComponent(code)}',
      ),
      headers: {..._headers, 'Authorization': 'Bearer $token'},
      authenticated: false,
    );
    final response = ApiResponse<CompanyData>.fromJson(_envelope(json), (
      value,
    ) {
      if (value == null) {
        throw const ApiException(ApiExceptionType.badResponse, statusCode: 404);
      }
      if (value is! Map<String, dynamic>) {
        throw const ApiException(ApiExceptionType.invalidResponse);
      }
      return CompanyData.fromJson(value);
    });
    final company = response.requireData();
    if (company.code.toUpperCase() != code.toUpperCase()) {
      throw const ApiException(ApiExceptionType.invalidResponse);
    }
    return company;
  }

  Future<Map<String, dynamic>?> appearance(CompanyData company) async {
    final json = await _api.getJson(
      _url(
        company.baseUrl,
        '/api/v1/appearance-setting/get-appearance-setting',
      ),
      headers: _headers,
      authenticated: false,
    );
    return ApiResponse<Map<String, dynamic>?>.fromJson(_envelope(json), (
      value,
    ) {
      if (value == null) return null;
      if (value is! Map<String, dynamic>) {
        throw const ApiException(ApiExceptionType.invalidResponse);
      }
      return value;
    }).data;
  }

  Future<Uint8List> logo(CompanyData company) => _api.getBytes(
    _url(
      company.baseUrl,
      '/api/v1/appearance-setting/get-appearance-setting/image',
    ),
    queryParameters: {'imageType': 'appLogo'},
    headers: _headers,
    authenticated: false,
  );

  Map<String, dynamic> _envelope(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.of(json);
    if (json['message'] is! String && json['error_description'] is String) {
      normalized['message'] = json['error_description'];
    }
    // Error envelopes may contain null/non-company data; parse the error first.
    if (json['success'] == false) normalized.remove('data');
    return normalized;
  }
}
