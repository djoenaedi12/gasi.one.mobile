import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../login/domain/saved_account.dart';
import '../../domain/account_key.dart';

class SwitchAccountSheet extends StatefulWidget {
  const SwitchAccountSheet({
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
  State<SwitchAccountSheet> createState() => _SwitchAccountSheetState();
}

class _SwitchAccountSheetState extends State<SwitchAccountSheet> {
  bool _busy = false;
  bool _failed = false;

  String _companyName(SavedAccount account) {
    final name = account.companyName.trim();
    return name.isEmpty ? account.key.companyCode : name;
  }

  Future<void> _switchAccount(AccountKey account) async {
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
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 50,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                color: colors.surface,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(strings.accounts, variant: AppTextVariant.title),
                    AppButton.link(
                      label: strings.close,
                      onPressed: _busy ? null : () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const AppDialogDivider(),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (
                      var index = 0;
                      index < widget.accounts.length;
                      index++
                    ) ...[
                      if (index > 0)
                        Divider(
                          height: 1,
                          indent: AppSpacing.sm,
                          endIndent: AppSpacing.sm,
                          color: colors.border,
                        ),
                      InkWell(
                        onTap: _busy
                            ? null
                            : () => _switchAccount(widget.accounts[index].key),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              AppInitialAvatar(
                                name: widget.accounts[index].username,
                                variant: AppInitialAvatarVariant.accent,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      widget.accounts[index].username,
                                      variant: AppTextVariant.title,
                                    ),
                                    const SizedBox(height: AppSpacing.xxs),
                                    AppText(
                                      _companyName(widget.accounts[index]),
                                      variant: AppTextVariant.bodySmall,
                                      tone: AppTextTone.muted,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 24,
                                child:
                                    widget.accounts[index].key == widget.active
                                    ? Icon(Icons.check, color: colors.primary)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (_failed) ...[
                      const SizedBox(height: AppSpacing.sm),
                      AppText(
                        AppLocalizations.of(context).operationFailed,
                        tone: AppTextTone.error,
                      ),
                    ],
                    if (_busy) ...[
                      const SizedBox(height: AppSpacing.sm),
                      LinearProgressIndicator(
                        color: colors.primary,
                        backgroundColor: colors.muted,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    AppButton.primary(
                      label: strings.addAccount,
                      icon: Icons.add,
                      expand: true,
                      onPressed: _busy ? null : () => widget.onAdd(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
