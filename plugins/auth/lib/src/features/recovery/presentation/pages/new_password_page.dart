import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_error_dialog.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import '../../domain/recovery_repository.dart';
import '../../domain/reset_link_context.dart';

class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({
    super.key,
    required this.repository,
    required this.token,
    required this.onComplete,
  });

  final RecoveryRepository repository;
  final String token;
  final Future<void> Function(BuildContext) onComplete;

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  ResetLinkContext? _link;
  bool _validating = true;
  bool _busy = false;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _validateLink());
  }

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _validateLink() async {
    AppLoading.show(status: AppLocalizations.of(context).loading);
    ResetLinkContext? link;
    try {
      final result = await widget.repository.validateResetLink(widget.token);
      if (result case Success<ResetLinkContext>(:final data)) link = data;
    } catch (_) {
      link = null;
    } finally {
      await AppLoading.dismiss();
    }
    if (!mounted) return;
    setState(() {
      _link = link;
      _validating = false;
    });
  }

  Future<void> _save() async {
    if (_busy || _form.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    AppLoading.show(status: AppLocalizations.of(context).loading);
    String? failureMessage;
    try {
      final result = await widget.repository.resetPassword(
        widget.token,
        _password.text,
        _confirmation.text,
      );
      if (!mounted) return;
      if (result is Success<void>) {
        _password.clear();
        _confirmation.clear();
        await widget.onComplete(context);
      } else if (result case FailureResult<void>(:final failure)) {
        failureMessage = failure.localizedMessage(AppLocalizations.of(context));
      }
    } catch (_) {
      if (mounted) {
        failureMessage = AppLocalizations.of(context).operationFailed;
      }
    } finally {
      await AppLoading.dismiss();
      if (mounted) setState(() => _busy = false);
    }
    if (failureMessage != null && mounted) {
      await showPreHomeErrorDialog(context, message: failureMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    final Widget content;
    if (_validating) {
      content = const SizedBox.shrink();
    } else if (_link == null) {
      content = _buildInvalidLink(context);
    } else {
      content = _buildForm(context, _link!);
    }
    return PopScope(
      canPop: !_busy && !_validating,
      child: PreHomeScaffold(
        showHeader: false,
        busy: _busy || _validating,
        appBar: AppTopBar(title: strings.newPassword),
        child: content,
      ),
    );
  }

  Widget _buildForm(BuildContext context, ResetLinkContext link) {
    final strings = AuthLocalizations.of(context);
    return AutofillGroup(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(child: AppIconTile(icon: Icons.password_outlined)),
            const SizedBox(height: AppSpacing.lg),
            AppValueField(
              label: strings.username,
              value: link.username,
              enabled: false,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextFormField(
              controller: _password,
              label: strings.newPassword,
              enabled: !_busy,
              obscureText: _obscurePassword,
              autofocus: true,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              suffixIcon: AppPasswordVisibilityButton(
                obscured: _obscurePassword,
                showLabel: strings.showPassword,
                hideLabel: strings.hidePassword,
                onPressed: _busy
                    ? null
                    : () =>
                          setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: (value) => value == null || value.isEmpty
                  ? strings.passwordRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextFormField(
              controller: _confirmation,
              label: strings.confirmPassword,
              enabled: !_busy,
              obscureText: _obscureConfirmation,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              suffixIcon: AppPasswordVisibilityButton(
                obscured: _obscureConfirmation,
                showLabel: strings.showPassword,
                hideLabel: strings.hidePassword,
                onPressed: _busy
                    ? null
                    : () => setState(
                        () => _obscureConfirmation = !_obscureConfirmation,
                      ),
              ),
              validator: (value) =>
                  value == null || value.isEmpty || value != _password.text
                  ? strings.passwordMismatch
                  : null,
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton.primary(
              label: strings.continueAction,
              onPressed: _busy ? null : _save,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvalidLink(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    final colors = context.appColors;
    return Column(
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
          onPressed: () => widget.onComplete(context),
          expand: true,
        ),
      ],
    );
  }
}
