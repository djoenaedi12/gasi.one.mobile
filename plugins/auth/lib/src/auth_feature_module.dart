import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import 'application/auth_session.dart';
import 'auth_routes.dart';
import 'features/accounts/presentation/pages/auth_add_account_page.dart';
import 'features/recovery/presentation/pages/auth_reset_password_page.dart';
import 'localization/l10n/auth_localizations.dart';
import 'presentation/pages/auth_page.dart';

/// Route and localization contributions owned by the authentication feature.
final class AuthFeatureModule implements AppFeatureModule {
  AuthFeatureModule({
    required this.session,
    required this.auth,
    required this.beginAddAccount,
    required this.welcome,
    required this.onAuthenticated,
    required this.onLanguageChanged,
    required this.onLoginEntered,
    this.onCompanyEntered,
  });

  final AuthSession session;
  final AuthProvider auth;
  final AuthProvider Function() beginAddAccount;
  final WidgetBuilder welcome;
  final Future<void> Function(BuildContext, AuthStatus) onAuthenticated;
  final Future<void> Function(BuildContext, String) onLanguageChanged;
  final VoidCallback onLoginEntered;
  final VoidCallback? onCompanyEntered;

  @override
  String get id => 'auth';

  @override
  Map<String, WidgetBuilder> get routes => {
    AuthRoutes.company: (_) => AuthPage(
      session: session,
      auth: auth,
      status: AuthStatus.companyRequired,
      onAuthenticated: onAuthenticated,
      onLanguageChanged: onLanguageChanged,
      onCompanyEntered: onCompanyEntered,
    ),
    AuthRoutes.login: (_) {
      onLoginEntered();
      return AuthPage(
        session: session,
        auth: auth,
        onAuthenticated: onAuthenticated,
        onLanguageChanged: onLanguageChanged,
      );
    },
    AuthRoutes.welcome: welcome,
    AuthRoutes.addAccount: (_) => AuthAddAccountPage(
      session: session,
      beginAddAccount: beginAddAccount,
      onAuthenticated: onAuthenticated,
      onLanguageChanged: onLanguageChanged,
    ),
    AuthRoutes.resetPassword: (context) {
      final arguments = ModalRoute.of(context)?.settings.arguments;
      return AuthResetPasswordPage(
        session: session,
        link: arguments is Uri ? arguments : null,
      );
    },
  };

  @override
  Set<String> get publicRoutes => const {
    AuthRoutes.company,
    AuthRoutes.login,
    AuthRoutes.welcome,
    AuthRoutes.resetPassword,
  };

  @override
  Iterable<PickerDefinitionBase> get pickers => const [];

  @override
  Iterable<NotificationDestinationResolver> get notificationResolvers =>
      const [];

  @override
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates => const [
    AuthLocalizations.delegate,
  ];

  @override
  Iterable<Locale> get supportedLocales => AuthLocalizations.supportedLocales;
}
