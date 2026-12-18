import 'package:gasione_core_starter/gasione_core_starter.dart';

final class AuthSessionData {
  const AuthSessionData({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.scope,
    required this.username,
    required this.jti,
    required this.deviceToken,
  });

  factory AuthSessionData.fromJson(Map<String, dynamic> json) {
    String requiredString(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw const ApiException(ApiExceptionType.invalidResponse);
      }
      return value;
    }

    String optionalString(String key) {
      final value = json[key];
      if (value == null) return '';
      if (value is! String) {
        throw const ApiException(ApiExceptionType.invalidResponse);
      }
      return value;
    }

    return AuthSessionData(
      accessToken: requiredString('access_token'),
      refreshToken: requiredString('refresh_token'),
      tokenType: optionalString('token_type'),
      scope: optionalString('scope'),
      username: requiredString('username'),
      jti: optionalString('jti'),
      deviceToken: optionalString('device_token'),
    );
  }

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final String scope;
  final String username;
  final String jti;
  final String deviceToken;

  Map<String, String> toPreferences() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'token_type': tokenType,
    'scope': scope,
    'jti': jti,
    'username': username,
    'device_token': deviceToken,
  };
}
