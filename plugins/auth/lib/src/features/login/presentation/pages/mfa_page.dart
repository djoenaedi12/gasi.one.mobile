import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_error_dialog.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import '../cubits/mfa_cubit.dart';

final class MfaPage extends StatefulWidget {
  const MfaPage({
    super.key,
    required this.auth,
    required this.challenge,
    required this.onAuthenticated,
    required this.onReturnToLogin,
    this.updatedChallenge,
  });

  final AuthProvider auth;
  final AuthMfaRequired? Function()? updatedChallenge;
  final AuthMfaRequired challenge;
  final Future<void> Function(BuildContext, AuthStatus) onAuthenticated;
  final Future<void> Function(BuildContext) onReturnToLogin;

  @override
  State<MfaPage> createState() => _MfaPageState();
}

final class _MfaPageState extends State<MfaPage> {
  final _form = GlobalKey<FormState>();
  final _otp = TextEditingController();
  late final MfaCubit _cubit;
  Timer? _timer;
  late int _seconds;
  DateTime? _expiresAt;
  late AuthMfaRequired _challenge;

  @override
  void initState() {
    super.initState();
    _cubit = MfaCubit(widget.auth);
    _challenge = widget.challenge;
    _seconds = _challenge.expiresInSeconds ?? 0;
    _expiresAt = _seconds > 0
        ? DateTime.now().add(Duration(seconds: _seconds))
        : null;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (_seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _seconds <= 1) {
        timer.cancel();
        if (mounted) setState(() => _seconds = 0);
        return;
      }
      setState(
        () => _seconds = (_expiresAt?.difference(DateTime.now()).inSeconds ?? 0)
            .clamp(0, 86400),
      );
    });
  }

  Future<void> _verify() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    AppLoading.show(status: AppLocalizations.of(context).loading);
    try {
      await _cubit.verify(_challenge.transactionId, _otp.text);
    } finally {
      await AppLoading.dismiss();
    }
  }

  Future<void> _resend() async {
    AppLoading.show(status: AppLocalizations.of(context).loading);
    try {
      await _cubit.resend(_challenge.transactionId);
      if (!mounted || _cubit.state.phase != MfaPhase.resent) return;
      final updated = widget.updatedChallenge?.call();
      if (updated == null || identical(updated, _challenge)) return;
      setState(() {
        _challenge = updated;
        _seconds = updated.expiresInSeconds ?? 0;
        _expiresAt = _seconds > 0
            ? DateTime.now().add(Duration(seconds: _seconds))
            : null;
      });
      _startTimer();
    } finally {
      await AppLoading.dismiss();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<MfaCubit, MfaState>(
    bloc: _cubit,
    listenWhen: (previous, current) => previous.phase != current.phase,
    listener: (context, state) async {
      if (state.session case AuthSessionReady(:final nextStatus)) {
        try {
          await widget.onAuthenticated(context, nextStatus);
        } catch (_) {
          _cubit.handoffFailed();
        }
      }
      if (!context.mounted) return;
      if (state.failure case final failure? when failure is! CancelledFailure) {
        final strings = AuthLocalizations.of(context);
        await showPreHomeErrorDialog(
          context,
          message: _failureText(failure, strings, AppLocalizations.of(context)),
        );
        if (!context.mounted) return;
        if (failure.code case 'OTP_LOCKED' || 'RESEND_INVALID') {
          await widget.onReturnToLogin(context);
        }
      }
    },
    builder: (context, state) {
      final strings = AuthLocalizations.of(context);
      final expiryMinutes = ((_challenge.expiresInSeconds ?? 0) / 60).ceil();
      return PopScope(
        canPop: !state.busy,
        child: PreHomeScaffold(
          showHeader: false,
          busy: state.busy,
          appBar: AppTopBar(title: strings.mfaTitle),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  child: AppIconTile(icon: Icons.mail_outline, iconSize: 28),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppText(strings.mfaCodeSent, textAlign: TextAlign.center),
                AppText(
                  _challenge.receiver,
                  textAlign: TextAlign.center,
                  variant: AppTextVariant.label,
                ),
                if (expiryMinutes > 0) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  AppText(
                    strings.mfaCodeExpires(expiryMinutes),
                    textAlign: TextAlign.center,
                    tone: AppTextTone.muted,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                AppOtpCodeField(
                  controller: _otp,
                  label: strings.otpCode,
                  enabled: !state.busy,
                  validator: (value) => value == null || value.length != 6
                      ? strings.otpLength
                      : null,
                  onSubmitted: _verify,
                ),
                if (state.phase == MfaPhase.resent) ...[
                  AppText(strings.otpResent, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.md),
                ],
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_seconds > 0)
                      AppText(
                        strings.resendCountdown(_formatDuration(_seconds)),
                        tone: AppTextTone.muted,
                      ),
                    AppButton.link(
                      label: strings.resendCode,
                      onPressed: state.busy || _seconds > 0 ? null : _resend,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  child: AppButton.primary(
                    label: strings.verify,
                    onPressed: state.busy ? null : _verify,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppText(
                  strings.otpNotArriving,
                  textAlign: TextAlign.center,
                  tone: AppTextTone.muted,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainder.toString().padLeft(2, '0')}';
  }

  String _failureText(
    Failure failure,
    AuthLocalizations strings,
    AppLocalizations shared,
  ) => switch (failure.code) {
    'OTP_INVALID' => strings.otpInvalid,
    'OTP_LOCKED' => strings.otpLocked,
    'OTP_EXPIRED' => strings.otpExpired,
    'RESEND_INVALID' => strings.otpTransactionInvalid,
    _ => failure.localizedMessage(shared),
  };
}
