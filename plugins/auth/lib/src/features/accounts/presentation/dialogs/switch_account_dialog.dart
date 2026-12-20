import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../login/domain/saved_account.dart';
import '../../domain/account_key.dart';

class SwitchAccountDialog extends StatefulWidget {
  const SwitchAccountDialog({
    super.key,
    required this.accounts,
    required this.active,
    required this.onSwitch,
    required this.onAdd,
  });
  final List<SavedAccount> accounts;
  final AccountKey? active;
  final Future<Result<void>> Function(BuildContext, AccountKey) onSwitch;
  final Future<void> Function(BuildContext) onAdd;
  @override
  State<SwitchAccountDialog> createState() => _SwitchAccountDialogState();
}

class _SwitchAccountDialogState extends State<SwitchAccountDialog> {
  bool _busy = false;
  bool _failed = false;

  String _companyName(SavedAccount account) {
    final name = account.companyName.trim();
    return name.isEmpty ? account.key.companyCode : name;
  }

  Future<void> _switchAccount(AccountKey account) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final result = await widget.onSwitch(context, account);
      if (mounted) {
        setState(() => _failed = result is FailureResult<void>);
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    final colors = context.appColors;
    return PopScope(
      canPop: !_busy,
      child: AppDialog(
        header: AppDialogHeader(
          title: strings.accounts,
          onClose: () {
            if (!_busy) Navigator.of(context).pop();
          },
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, account) in widget.accounts.indexed) ...[
                if (index > 0) Divider(height: 1, color: colors.border),
                InkWell(
                  onTap: _busy ? null : () => _switchAccount(account.key),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        AppInitialAvatar(
                          name: account.username,
                          variant: AppInitialAvatarVariant.accent,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                account.username,
                                variant: AppTextVariant.title,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              AppText(
                                _companyName(account),
                                variant: AppTextVariant.bodySmall,
                                tone: AppTextTone.muted,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 24,
                          child: account.key == widget.active
                              ? Icon(Icons.check, color: colors.primary)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        footer: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              if (_failed)
                AppText(
                  AppLocalizations.of(context).operationFailed,
                  tone: AppTextTone.error,
                ),
              if (_busy)
                LinearProgressIndicator(
                  color: colors.primary,
                  backgroundColor: colors.muted,
                ),
              AppButton.primary(
                label: strings.addAccount,
                icon: Icons.add,
                expand: true,
                onPressed: _busy ? null : () => widget.onAdd(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
