import 'dart:convert';
import 'dart:io';

import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../storage/installed_session_storage.dart';

/// Separate transport: a refresh request must never trigger another refresh.
final class TenantTokenRefresher {
  TenantTokenRefresher({
    required this.api,
    required this.local,
    required this.runtime,
    required this.language,
  });

  final ApiClient api;
  final InstalledSessionStorage local;
  final AppRuntime runtime;
  final String Function() language;

  Future<({String accessToken, String refreshToken})> call(String token) async {
    final company = local.readCompany();
    final response = await api.postForm(
      '${company.baseUrl}/oauth/token',
      data: {'grant_type': 'refresh_token', 'refresh_token': token},
      headers: {
        'Authorization':
            'Basic ${base64Encode(utf8.encode('${company.clientId}:${company.clientSecret}'))}',
        'Device':
            '${Platform.operatingSystem}/${Platform.operatingSystemVersion}',
        'Version': runtime.info.version,
        'Accept-Language': language(),
        'X-Device-Token': local.deviceToken,
      },
      authenticated: false,
    );
    final access = response['access_token'];
    final refresh = response['refresh_token'];
    if (access is! String ||
        access.isEmpty ||
        refresh is! String ||
        refresh.isEmpty) {
      throw const ApiException(ApiExceptionType.invalidResponse);
    }
    return (accessToken: access, refreshToken: refresh);
  }
}
