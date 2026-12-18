import 'package:flutter/material.dart';

import '../../../../application/auth_session.dart';
import 'verification_type_page.dart';

class AuthVerificationSettingsPage extends StatelessWidget {
  const AuthVerificationSettingsPage({
    super.key,
    required this.session,
    this.changePin = false,
  });

  final AuthSession session;
  final bool changePin;

  @override
  Widget build(BuildContext context) => VerificationTypePage(
    auth: session,
    verification: session.verification,
    username: session.username,
    changePin: changePin,
    requireCurrentVerification: false,
  );
}
