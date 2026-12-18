import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../application/auth_session.dart';
import '../../auth_routes.dart';
import '../../features/company/presentation/pages/company_page.dart';
import '../../features/login/domain/saved_account.dart';
import '../../features/login/presentation/pages/account_selection_page.dart';
import '../../features/login/presentation/pages/login_page.dart';
import '../../features/login/presentation/pages/mfa_page.dart';
import '../../features/recovery/presentation/pages/forgot_password_page.dart';
import '../../features/verification/presentation/pages/auth_verification_page.dart';
import '../../features/verification/presentation/pages/auth_verification_setup_page.dart';

/// Entry page for the company, login, MFA, and verification flow.
/// Host navigation supplies a session and the action after authentication.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.session,
    required this.auth,
    required this.onAuthenticated,
    required this.onLanguageChanged,
    this.status = AuthStatus.loginRequired,
    this.onCompanyEntered,
  }) : assert(status != AuthStatus.authenticated);

  final AuthSession session;
  final AuthProvider auth;
  final AuthStatus status;
  final Future<void> Function(BuildContext, AuthStatus) onAuthenticated;
  final Future<void> Function(BuildContext, String) onLanguageChanged;
  // TRANSITION[LEGACY-ENTRY-NOTICES]: retained update/device-policy notices.
  final VoidCallback? onCompanyEntered;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case AuthStatus.companyRequired:
        return _companyPage(context);
      case AuthStatus.loginRequired:
        return _returningLoginPage(context);
      case AuthStatus.verificationRequired:
        return AuthVerificationPage(
          session: session,
          auth: auth,
          onAuthenticated: onAuthenticated,
        );
      case AuthStatus.verificationSetupRequired:
        return AuthVerificationSetupPage(
          session: session,
          auth: auth,
          onAuthenticated: onAuthenticated,
        );
      case AuthStatus.authenticated:
        throw StateError('Authenticated users must open Home.');
    }
  }

  Widget _companyPage(BuildContext context) => CompanyPage(
    auth: auth,
    onSelected: (context) {
      if (context.mounted) {
        Navigator.of(
          context,
        ).pushReplacement<void, void>(MaterialPageRoute(builder: _loginPage));
      }
      return Future<void>.value();
    },
    onLanguageChanged: onLanguageChanged,
    onEntered: onCompanyEntered,
    loadHistory: session.companyHistory,
  );

  Widget _returningLoginPage(BuildContext context) {
    final last = session.lastUsername;
    final account = session
        .savedAccounts()
        .where((entry) => entry.username == last)
        .firstOrNull;
    return account == null
        ? _loginPage(context)
        : _buildSignInPage(context, account: account);
  }

  Widget _loginPage(BuildContext context) {
    final accounts = session.savedAccounts();
    if (accounts.length <= 1) {
      return _buildSignInPage(context, account: accounts.firstOrNull);
    }
    return AccountSelectionPage(
      accounts: accounts,
      companyName: session.companyName,
      onSelected: (context, account) async {
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (context) => _buildSignInPage(context, account: account),
          ),
        );
      },
      onRemove: (account) async {
        await session.removeAccount(account);
        if (!context.mounted) return;
        Navigator.of(
          context,
        ).pushReplacement<void, void>(MaterialPageRoute(builder: _loginPage));
      },
      onDifferentUser: (context) async {
        await Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (context) => _buildSignInPage(context)),
        );
      },
      onChangeCompany: _changeCompany,
      onLanguageChanged: onLanguageChanged,
    );
  }

  Future<void> _changeCompany(BuildContext context) async {
    final result = await auth.clearCompany();
    if (result is FailureResult<void>) {
      throw StateError('Could not clear company.');
    }
    if (!context.mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil<void>(AuthRoutes.company, (_) => false);
  }

  Widget _buildSignInPage(BuildContext context, {SavedAccount? account}) =>
      LoginPage(
        account: account,
        onDifferentUser: session.savedAccounts().isEmpty
            ? null
            : (context) async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (context) =>
                        account == null || session.savedAccounts().length > 1
                        ? _loginPage(context)
                        : _buildSignInPage(context),
                  ),
                );
              },
        auth: auth,
        loadBranding: session.branding,
        loadNotice: session.notice,
        dismissNotice: session.dismissNotice,
        onAuthenticated: onAuthenticated,
        onMfaRequired: (context, challenge) => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => MfaPage(
              auth: auth,
              challenge: challenge,
              updatedChallenge: () => session.currentChallenge,
              onAuthenticated: onAuthenticated,
              onReturnToLogin: (context) async {
                Navigator.of(context).pop();
              },
            ),
          ),
        ),
        onForgotPassword: (context) => Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => ForgotPasswordPage(auth: auth)),
        ),
        onChangeCompany: _changeCompany,
        onLanguageChanged: onLanguageChanged,
      );
}
