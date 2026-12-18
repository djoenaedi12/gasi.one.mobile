import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_error_dialog.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import '../../../help/presentation/pages/sign_in_help_page.dart';
import '../../domain/saved_account.dart';

class AccountSelectionPage extends StatefulWidget {
  const AccountSelectionPage({
    super.key,
    required this.accounts,
    required this.companyName,
    required this.onSelected,
    required this.onRemove,
    required this.onDifferentUser,
    required this.onChangeCompany,
    required this.onLanguageChanged,
  });
  final List<SavedAccount> accounts;
  final String companyName;
  final Future<void> Function(BuildContext, SavedAccount) onSelected;
  final Future<void> Function(SavedAccount) onRemove;
  final Future<void> Function(BuildContext) onDifferentUser;
  final Future<void> Function(BuildContext) onChangeCompany;
  final Future<void> Function(BuildContext, String) onLanguageChanged;
  @override
  State<AccountSelectionPage> createState() => _AccountSelectionPageState();
}

class _AccountSelectionPageState extends State<AccountSelectionPage> {
  bool _busy = false;
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        await showPreHomeErrorDialog(
          context,
          message: AppLocalizations.of(context).operationFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    return PopScope(
      canPop: !_busy,
      child: PreHomeScaffold(
        busy: _busy,
        onLanguageChanged: (language) =>
            _run(() => widget.onLanguageChanged(context, language)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppValueField(
              label: strings.companyLabel,
              value: widget.companyName,
              enabled: !_busy,
              trailing: AppButton.ghost(
                label: strings.change,
                compact: true,
                onPressed: _busy
                    ? null
                    : () => _run(() => widget.onChangeCompany(context)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppText(
              strings.whoIsSigningIn,
              variant: AppTextVariant.headingSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppText(strings.savedAccountsDescription),
            const SizedBox(height: AppSpacing.lg),
            for (final account in widget.accounts) ...[
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                onTap: _busy
                    ? null
                    : () => _run(() => widget.onSelected(context, account)),
                child: Row(
                  children: [
                    AppInitialAvatar(
                      name: _displayName(account),
                      initialCount: 1,
                      variant: AppInitialAvatarVariant.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            _displayName(account),
                            variant: AppTextVariant.title,
                          ),
                          AppText(
                            account.username,
                            variant: AppTextVariant.bodySmall,
                            tone: AppTextTone.muted,
                          ),
                        ],
                      ),
                    ),
                    AppButton.ghost(
                      label: strings.removeAccount,
                      onPressed: _busy
                          ? null
                          : () => _removeAccount(account, strings),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.sm),
            AppButton.ghost(
              label: strings.differentUser,
              onPressed: _busy
                  ? null
                  : () => _run(() => widget.onDifferentUser(context)),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: AppText(strings.companyContact)),
                AppButton.ghost(
                  label: strings.help,
                  icon: Icons.help_outline,
                  compact: true,
                  onPressed: _busy
                      ? null
                      : () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => const SignInHelpPage(),
                          ),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _displayName(SavedAccount account) {
    final name = account.displayName.trim();
    return name.isEmpty ? account.username : name;
  }

  Future<void> _removeAccount(
    SavedAccount account,
    AuthLocalizations strings,
  ) => _run(() async {
    final remove = await AppConfirmDialog.show(
      context,
      title: strings.removeAccountTitle,
      message: strings.removeAccountMessage(_displayName(account)),
      cancelLabel: strings.cancel,
      confirmLabel: strings.removeAccount,
      destructive: true,
    );
    if (remove) await widget.onRemove(account);
  });
}
