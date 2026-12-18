/// Configuration for directory bootstrap credentials.
///
/// These credentials are always separate from tenant user sessions.
class AuthDirectoryConfiguration {
  const AuthDirectoryConfiguration({
    required this.baseUrl,
    required this.clientId,
    required this.clientSecret,
    required this.username,
    required this.password,
  });

  final String baseUrl;
  final String clientId;
  final String clientSecret;
  final String username;
  final String password;
}
