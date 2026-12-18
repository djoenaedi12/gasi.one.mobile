import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../application/auth_session.dart';
import '../../../../auth_routes.dart';
import 'auth_verification_setup_page.dart';
import 'local_verification_page.dart';

class AuthVerificationPage extends StatelessWidget {
  const AuthVerificationPage({
    super.key,
    required this.session,
    required this.auth,
    required this.onAuthenticated,
  });

  final AuthSession session;
  final AuthProvider auth;
  final Future<void> Function(BuildContext, AuthStatus) onAuthenticated;

  @override
  Widget build(BuildContext context) => LocalVerificationPage(
    verification: session.verification,
    onUsePassword: (context) async {
      if (context.mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil<void>(AuthRoutes.login, (_) => false);
      }
    },
    onVerified: (context) => onAuthenticated(context, AuthStatus.authenticated),
    onSetupRequired: (context) async {
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(
          builder: (_) => AuthVerificationSetupPage(
            session: session,
            auth: auth,
            onAuthenticated: onAuthenticated,
            requireCredentials: true,
          ),
        ),
      );
    },
  );
}
