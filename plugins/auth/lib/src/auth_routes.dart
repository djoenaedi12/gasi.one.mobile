/// Named routes contributed by the authentication feature.
///
/// Keep route paths here so pages, the feature module, the host, and legacy
/// adapters all use one source of truth.
abstract final class AuthRoutes {
  static const company = '/auth/company';
  static const login = '/auth/login';
  static const welcome = '/auth/welcome';
  static const addAccount = '/auth/add-account';
  static const resetPassword = '/auth/password/reset';
}
