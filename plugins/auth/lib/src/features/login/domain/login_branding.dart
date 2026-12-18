final class LoginBranding {
  const LoginBranding({
    required this.companyName,
    required this.appName,
    required this.welcomeText,
    this.logoPath,
  });

  final String companyName;
  final String appName;
  final String welcomeText;
  final String? logoPath;
}
