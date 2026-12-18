import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../application/auth_session.dart';
import 'verification_setup_page.dart';
import 'verification_type_page.dart';

class AuthVerificationSetupPage extends StatelessWidget {
  const AuthVerificationSetupPage({
    super.key,
    required this.session,
    required this.auth,
    required this.onAuthenticated,
    this.requireCredentials = false,
  });

  final AuthSession session;
  final AuthProvider auth;
  final Future<void> Function(BuildContext, AuthStatus) onAuthenticated;
  final bool requireCredentials;

  @override
  Widget build(BuildContext context) => requireCredentials
      ? VerificationTypePage(
          auth: auth,
          verification: session.verification,
          username: session.username,
          onSaved: (context) =>
              onAuthenticated(context, AuthStatus.authenticated),
        )
      : VerificationSetupPage(
          verification: session.verification,
          onCompleted: (context) =>
              onAuthenticated(context, AuthStatus.authenticated),
        );
}
