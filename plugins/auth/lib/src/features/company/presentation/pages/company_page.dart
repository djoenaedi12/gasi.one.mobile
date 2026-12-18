import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_error_dialog.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import '../../domain/entities/company_history_entry.dart';
import '../cubits/company_cubit.dart';

class CompanyPage extends StatefulWidget {
  const CompanyPage({
    super.key,
    required this.auth,
    required this.onSelected,
    required this.onLanguageChanged,
    this.onEntered,
    this.loadHistory,
  });
  final AuthProvider auth;
  final Future<void> Function(BuildContext) onSelected;
  final Future<void> Function(BuildContext, String) onLanguageChanged;
  final VoidCallback? onEntered;
  final List<CompanyHistoryEntry> Function()? loadHistory;
  @override
  State<CompanyPage> createState() => _CompanyPageState();
}

class _CompanyPageState extends State<CompanyPage> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  late final CompanyCubit _cubit;
  late final List<CompanyHistoryEntry> _history;
  bool _changingLanguage = false;

  @override
  void initState() {
    super.initState();
    _cubit = CompanyCubit(widget.auth);
    _history = widget.loadHistory?.call() ?? const [];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onEntered?.call();
    });
  }

  @override
  void dispose() {
    _code.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _submit([String? code]) async {
    if (_changingLanguage || _cubit.state.busy) return;
    if (code != null) _code.text = code;
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    AppLoading.show(status: AppLocalizations.of(context).loading);
    try {
      await _cubit.submit(_code.text);
    } finally {
      await AppLoading.dismiss();
    }
  }

  Future<void> _changeLanguage(String language) async {
    if (_changingLanguage || _cubit.state.busy) return;
    setState(() => _changingLanguage = true);
    try {
      await widget.onLanguageChanged(context, language);
    } catch (_) {
      if (mounted) {
        await showPreHomeErrorDialog(
          context,
          message: AppLocalizations.of(context).operationFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _changingLanguage = false);
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<CompanyCubit, CompanyState>(
    bloc: _cubit,
    listenWhen: (before, after) => before.phase != after.phase,
    listener: (context, state) async {
      if (state.phase == CompanyPhase.selected) {
        try {
          await widget.onSelected(context);
        } catch (_) {
          _cubit.handoffFailed();
        }
        return;
      }

      if (state.phase == CompanyPhase.failed &&
          state.failure != null &&
          state.failure is! CancelledFailure) {
        final strings = AuthLocalizations.of(context);
        final shared = AppLocalizations.of(context);
        final failure = state.failure!;
        final retry = await AppResultDialog.show<bool>(
          context,
          barrierDismissible: false,
          builder: (dialogContext) => AppResultContent(
            status: AppResultStatus.failure,
            title: shared.operationFailed,
            message: failure is NotFoundFailure
                ? strings.companyNotFound
                : failure.localizedMessage(shared),
            primaryActionLabel: strings.tryAgain,
            onPrimaryAction: () => Navigator.pop(dialogContext, true),
            secondaryActionLabel: strings.cancel,
            onSecondaryAction: () => Navigator.pop(dialogContext, false),
          ),
        );
        if (retry == true && mounted) await _submit();
      }
    },
    builder: (context, state) {
      final strings = AuthLocalizations.of(context);
      final colors = context.appColors;
      final busy = state.busy || _changingLanguage;
      return PopScope(
        canPop: !busy,
        child: PreHomeScaffold(
          busy: busy,
          onLanguageChanged: _changeLanguage,
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText(
                  strings.companyWelcome,
                  variant: AppTextVariant.headingSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText(strings.companyDescription),
                const SizedBox(height: AppSpacing.lg),
                AppTextFormField(
                  controller: _code,
                  label: strings.companyCode,
                  enabled: !busy,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [_UpperCaseFormatter()],
                  validator: (value) => value == null || value.trim().isEmpty
                      ? strings.companyRequired
                      : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: AppSpacing.md + AppSpacing.xxs),
                AppButton.primary(
                  label: strings.companyContinue,
                  onPressed: busy ? null : () => _submit(),
                  expand: true,
                ),
                if (_history.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg + AppSpacing.xxs),
                  AppText(
                    strings.recentCompanies,
                    variant: AppTextVariant.label,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final row in _history)
                    AppCard(
                      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                      padding: EdgeInsets.zero,
                      onTap: busy ? null : () => _submit(row.code),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(AppSpacing.md),
                        leading: const AppIconTile(
                          icon: Icons.apartment_outlined,
                          size: 44,
                          iconSize: 22,
                          radius: AppRadius.md,
                        ),
                        title: AppText(row.name, variant: AppTextVariant.title),
                        subtitle: AppText(
                          '${row.code} · ${row.accountCount == 0 ? strings.noSavedAccounts : strings.accountCount(row.accountCount)}',
                          variant: AppTextVariant.label,
                          tone: AppTextTone.muted,
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: colors.foreground,
                          size: 22,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
