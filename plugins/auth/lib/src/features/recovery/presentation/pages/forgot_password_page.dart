import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_error_dialog.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import '../cubits/forgot_password_cubit.dart';

final class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, required this.auth});

  final AuthProvider auth;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

final class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  late final ForgotPasswordCubit _cubit;
  Timer? _resendTimer;
  bool _sent = false;
  int _resendSeconds = 0;

  @override
  void initState() {
    super.initState();
    _cubit = ForgotPasswordCubit(widget.auth);
  }

  Future<void> _submit() async {
    if (_sent) {
      if (_resendSeconds > 0) return;
    } else if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    AppLoading.show(status: AppLocalizations.of(context).loading);
    try {
      await _cubit.submit(_username.text);
    } finally {
      await AppLoading.dismiss();
    }
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() {
      _sent = true;
      _resendSeconds = 60;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  String _formatDuration(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:'
      '${(seconds % 60).toString().padLeft(2, '0')}';

  Future<void> _openEmailApp() async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri(scheme: 'mailto'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // The shared error dialog below is the user-facing fallback.
    }
    if (!opened && mounted) {
      await showPreHomeErrorDialog(
        context,
        message: AuthLocalizations.of(context).openEmailAppFailed,
      );
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _username.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
    bloc: _cubit,
    listenWhen: (previous, current) => previous.phase != current.phase,
    listener: (context, state) async {
      if (state.phase == ForgotPasswordPhase.sent) {
        _startResendCountdown();
      }
      if (state.failure case final failure? when failure is! CancelledFailure) {
        await showPreHomeErrorDialog(
          context,
          message: failure.localizedMessage(AppLocalizations.of(context)),
        );
      }
    },
    builder: (context, state) {
      final strings = AuthLocalizations.of(context);
      return PopScope(
        canPop: !state.busy,
        child: PreHomeScaffold(
          showHeader: false,
          busy: state.busy,
          appBar: _sent ? null : AppTopBar(title: strings.forgotPasswordTitle),
          child: _sent
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    const Align(
                      child: AppIconTile(
                        icon: Icons.mail_outline,
                        iconSize: 28,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppText(
                      strings.passwordResetLinkSentTitle,
                      textAlign: TextAlign.center,
                      variant: AppTextVariant.headingSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppText(
                      strings.passwordResetEmailInstruction,
                      textAlign: TextAlign.center,
                      tone: AppTextTone.muted,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Align(
                      child: AppButton.primary(
                        label: strings.openEmailApp,
                        onPressed: state.busy ? null : _openEmailApp,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (_resendSeconds > 0)
                          AppText(
                            strings.resendLinkCountdown(
                              _formatDuration(_resendSeconds),
                            ),
                            tone: AppTextTone.muted,
                          ),
                        AppButton.link(
                          label: strings.resendLink,
                          onPressed: state.busy || _resendSeconds > 0
                              ? null
                              : _submit,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton.ghost(
                      label: strings.backToLogin,
                      onPressed: state.busy
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppText(
                      strings.passwordResetNotArriving,
                      textAlign: TextAlign.center,
                      tone: AppTextTone.muted,
                    ),
                  ],
                )
              : Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppText(strings.forgotPasswordDescription),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextFormField(
                        controller: _username,
                        label: strings.username,
                        hint: strings.usernameHint,
                        enabled: !state.busy,
                        autofocus: true,
                        autofillHints: const [AutofillHints.username],
                        textInputAction: TextInputAction.done,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? strings.usernameRequired
                            : null,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton.primary(
                        label: strings.sendResetInstructions,
                        onPressed: state.busy ? null : _submit,
                        expand: true,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton.ghost(
                        label: strings.backToLogin,
                        onPressed: state.busy
                            ? null
                            : () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
        ),
      );
    },
  );
}
