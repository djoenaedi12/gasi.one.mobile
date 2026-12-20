import 'package:flutter/material.dart';

import '../../../../application/auth_session.dart';
import '../pages/verification_type_page.dart';

class AuthVerificationSettingsDialog extends StatelessWidget {
  const AuthVerificationSettingsDialog({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) => VerificationTypePage(
    auth: session,
    verification: session.verification,
    username: session.username,
    asDialog: true,
    requireCurrentVerification: false,
  );
}
