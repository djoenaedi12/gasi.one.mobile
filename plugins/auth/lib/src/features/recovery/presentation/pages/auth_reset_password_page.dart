import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../application/auth_session.dart';
import '../../../../auth_routes.dart';
import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import 'new_password_page.dart';

class AuthResetPasswordPage extends StatelessWidget {
  const AuthResetPasswordPage({
    super.key,
    required this.session,
    required this.link,
  });
  final AuthSession session;
  final Uri? link;

  @override
  Widget build(BuildContext context) {
    final token = session.resetToken(link);
    if (token == null) {
      return _InvalidResetLinkPage(onComplete: () => _complete(context));
    }
    return NewPasswordPage(
      repository: session.recovery,
      token: token,
      onComplete: _complete,
    );
  }

  Future<void> _complete(BuildContext context) async {
    final result = await session.clearSession();
    if (result is FailureResult<void>) {
      throw StateError('Could not clear the old session.');
    }
    if (context.mounted) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AuthRoutes.welcome, (_) => false);
    }
  }
}

class _InvalidResetLinkPage extends StatelessWidget {
  const _InvalidResetLinkPage({required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    final colors = context.appColors;
    return PreHomeScaffold(
      showHeader: false,
      appBar: AppTopBar(title: strings.newPassword),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.link_off_outlined, color: colors.destructive, size: 72),
          const SizedBox(height: AppSpacing.lg),
          AppText(
            strings.invalidResetLink,
            textAlign: TextAlign.center,
            variant: AppTextVariant.headingSmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton.primary(
            label: strings.backToLogin,
            onPressed: onComplete,
            expand: true,
          ),
        ],
      ),
    );
  }
}
