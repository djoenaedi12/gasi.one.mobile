import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../application/auth_session.dart';
import '../../../../auth_routes.dart';
import '../../domain/account_key.dart';
import 'switch_account_dialog.dart';

class AuthAccountsDialog extends StatelessWidget {
  const AuthAccountsDialog({
    super.key,
    required this.session,
    required this.switchAccount,
    required this.onAuthenticated,
  });

  final AuthSession session;
  final Future<Result<AuthStatus>> Function(AccountKey) switchAccount;
  final Future<void> Function(BuildContext, AuthStatus) onAuthenticated;

  @override
  Widget build(BuildContext context) => SwitchAccountDialog(
    accounts: session.groupAccounts,
    active: session.activeAccount,
    onSwitch: (context, key) async {
      final result = await switchAccount(key);
      if (result is FailureResult<AuthStatus>) {
        return FailureResult(result.failure);
      }

      final success = result as Success<AuthStatus>;
      if (context.mounted) {
        await onAuthenticated(context, success.data);
      }
      return const Success(null);
    },
    onAdd: (context) async {
      final navigator = Navigator.of(context, rootNavigator: true);
      navigator.pop();
      await navigator.pushNamed<void>(AuthRoutes.addAccount);
    },
  );
}
