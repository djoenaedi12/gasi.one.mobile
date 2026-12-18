import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import '../../domain/local_verification_method.dart';
import '../../domain/local_verification_repository.dart';

final class LocalVerificationPage extends StatefulWidget {
  const LocalVerificationPage({
    super.key,
    required this.verification,
    required this.onVerified,
    required this.onSetupRequired,
    this.onUsePassword,
  });

  final LocalVerificationRepository verification;
  final Future<void> Function(BuildContext)? onUsePassword;
  final Future<void> Function(BuildContext) onVerified;
  final Future<void> Function(BuildContext) onSetupRequired;

  @override
  State<LocalVerificationPage> createState() => _LocalVerificationPageState();
}

final class _LocalVerificationPageState extends State<LocalVerificationPage> {
  String _pin = '';
  bool _busy = false;
  bool _failed = false;
  bool _faceAvailable = false;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    if (widget.verification.method == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSetupRequired(context);
      });
      return;
    }
    if (widget.verification.method == LocalVerificationMethod.biometric) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
      widget.verification.faceAvailable.then((value) {
        if (mounted) setState(() => _faceAvailable = value);
      });
    }
  }

  Future<void> _complete() async {
    if (mounted) await widget.onVerified(context);
  }

  Future<void> _authenticate() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final strings = AuthLocalizations.of(context);
    var verified = false;
    AppLoading.show(status: AppLocalizations.of(context).loading);
    try {
      verified = await widget.verification.authenticate(
        _faceAvailable
            ? strings.biometricReasonWithFace
            : strings.biometricReason,
      );
    } catch (_) {
      verified = false;
    } finally {
      await AppLoading.dismiss();
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = !verified;
    });
    if (verified) await _complete();
  }

  Future<void> _digit(String digit) async {
    if (_busy || _pin.length >= 6) return;
    setState(() {
      _pin += digit;
      _failed = false;
    });
    if (_pin.length == 6) await _verifyPin(_pin);
  }

  void _backspace() {
    if (_busy || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _failed = false;
    });
  }

  Future<void> _verifyPin(String value) async {
    if (_busy) return;
    setState(() => _busy = true);
    var verified = false;
    AppLoading.show(status: AppLocalizations.of(context).loading);
    try {
      verified = await widget.verification.verifyPin(value);
    } catch (_) {
      verified = false;
    } finally {
      await AppLoading.dismiss();
    }
    if (!mounted) return;
    if (verified) {
      setState(() => _busy = false);
      await _complete();
      return;
    }

    setState(() {
      _busy = false;
      _failed = true;
      _attempts++;
      _pin = '';
    });
    if (_attempts >= 5 && widget.onUsePassword != null) {
      await _offerPasswordFallback();
    }
  }

  Future<void> _offerPasswordFallback() async {
    final strings = AuthLocalizations.of(context);
    final accepted = await AppConfirmDialog.show(
      context,
      title: strings.forgotPin,
      message: strings.pinAttemptsExceeded,
      cancelLabel: strings.cancel,
      confirmLabel: strings.usePassword,
    );
    if (accepted && mounted) await widget.onUsePassword!(context);
  }

  Future<void> _forgotPin() async {
    final strings = AuthLocalizations.of(context);
    final accepted = await AppConfirmDialog.show(
      context,
      title: strings.forgotPin,
      message: strings.forgotPinDescription,
      cancelLabel: strings.cancel,
      confirmLabel: strings.continueAction,
    );
    if (!accepted) return;
    await widget.verification.removePin();
    if (mounted) await widget.onUsePassword!(context);
  }

  @override
  Widget build(BuildContext context) {
    final method = widget.verification.method;
    return PopScope(
      canPop: false,
      child: PreHomeScaffold(
        busy: _busy,
        showHeader: false,
        centerContent: method != null,
        child: method == LocalVerificationMethod.pin
            ? _buildPinUnlock(context)
            : _buildBiometricUnlock(context),
      ),
    );
  }

  Widget _buildPinUnlock(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    return Column(
      key: const Key('pin-unlock-content'),
      children: [
        const AppIconTile(icon: Icons.lock_outline),
        const SizedBox(height: AppSpacing.lg),
        AppText(
          strings.enterPin,
          textAlign: TextAlign.center,
          variant: AppTextVariant.headingSmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPinDots(filledCount: _pin.length),
        if (_failed)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: AppText(
              strings.pinIncorrect,
              textAlign: TextAlign.center,
              tone: AppTextTone.error,
            ),
          ),
        const SizedBox(height: AppSpacing.xl),
        AppNumericPinPad(
          enabled: !_busy,
          onDigit: _digit,
          onBackspace: _backspace,
        ),
        if (widget.onUsePassword != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AppButton.ghost(
            label: strings.usePassword,
            onPressed: _busy ? null : () => widget.onUsePassword!(context),
          ),
          AppButton.ghost(
            label: strings.forgotPin,
            onPressed: _busy ? null : _forgotPin,
          ),
        ],
      ],
    );
  }

  Widget _buildBiometricUnlock(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    return Column(
      key: const Key('biometric-unlock-content'),
      children: [
        AppIconTile(
          icon: _faceAvailable ? Icons.face_outlined : Icons.fingerprint,
          iconSize: 36,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppText(
          _faceAvailable
              ? strings.biometricPromptWithFace
              : strings.biometricPrompt,
          textAlign: TextAlign.center,
          variant: AppTextVariant.headingSmall,
        ),
        if (_failed) ...[
          const SizedBox(height: AppSpacing.md),
          AppText(
            strings.biometricFailed,
            textAlign: TextAlign.center,
            tone: AppTextTone.error,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton.primary(
          label: strings.tryAgain,
          onPressed: _busy ? null : _authenticate,
          expand: true,
        ),
        if (widget.onUsePassword != null) ...[
          const SizedBox(height: AppSpacing.xs),
          AppButton.ghost(
            label: strings.usePassword,
            onPressed: _busy ? null : () => widget.onUsePassword!(context),
          ),
        ],
      ],
    );
  }
}
