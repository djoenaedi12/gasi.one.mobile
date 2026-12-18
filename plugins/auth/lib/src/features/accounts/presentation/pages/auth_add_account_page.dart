import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../application/auth_session.dart';
import '../../../company/presentation/pages/company_page.dart';
import '../../../login/presentation/pages/login_page.dart';
import '../../../login/presentation/pages/mfa_page.dart';
import '../../../recovery/presentation/pages/forgot_password_page.dart';

class AuthAddAccountPage extends StatelessWidget {
  const AuthAddAccountPage({
    super.key,
    required this.session,
    required this.beginAddAccount,
    required this.onAuthenticated,
    required this.onLanguageChanged,
  });

  final AuthSession session;
  final AuthProvider Function() beginAddAccount;
  final Future<void> Function(BuildContext, AuthStatus) onAuthenticated;
  final Future<void> Function(BuildContext, String) onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final staged = beginAddAccount();
    return _AddAccountFlow(
      onClose: session.closeAddAccount,
      companyBuilder: (context, selected) => CompanyPage(
        auth: staged,
        onSelected: (_) async {
          selected();
        },
        onLanguageChanged: onLanguageChanged,
        loadHistory: session.companyHistory,
      ),
      loginBuilder: (context, chooseCompany) => LoginPage(
        auth: staged,
        isAddingAccount: true,
        loadBranding: () async => session.stagedBranding,
        loadNotice: () async => null,
        dismissNotice: (_) async {},
        onAuthenticated: onAuthenticated,
        onMfaRequired: (context, challenge) => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => MfaPage(
              auth: staged,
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
          MaterialPageRoute(builder: (_) => ForgotPasswordPage(auth: staged)),
        ),
        onDifferentUser: (context) async {
          Navigator.of(context).pop();
        },
        onChangeCompany: (_) async {
          await staged.clearCompany();
          chooseCompany();
        },
        onLanguageChanged: onLanguageChanged,
      ),
    );
  }
}

/// Keeps the active account intact while the new tenant is selected and signed in.
class _AddAccountFlow extends StatefulWidget {
  const _AddAccountFlow({
    required this.companyBuilder,
    required this.loginBuilder,
    required this.onClose,
  });
  final Widget Function(BuildContext, VoidCallback) companyBuilder;
  final Widget Function(BuildContext, VoidCallback) loginBuilder;
  final VoidCallback onClose;
  @override
  State<_AddAccountFlow> createState() => _AddAccountFlowState();
}

class _AddAccountFlowState extends State<_AddAccountFlow> {
  bool _selected = false;
  @override
  void dispose() {
    widget.onClose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _selected
      ? widget.loginBuilder(context, () => setState(() => _selected = false))
      : widget.companyBuilder(context, () => setState(() => _selected = true));
}
