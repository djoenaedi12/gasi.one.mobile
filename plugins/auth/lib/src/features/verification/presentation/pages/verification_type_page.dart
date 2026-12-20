import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../domain/local_verification_method.dart';
import '../../domain/local_verification_repository.dart';
import 'pin_create_page.dart';

class VerificationTypePage extends StatefulWidget {
  const VerificationTypePage({
    super.key,
    required this.auth,
    required this.verification,
    required this.username,
    this.changePin = false,
    this.asDialog = false,
    this.requireCurrentVerification = true,
    this.onSaved,
  });
  final AuthProvider auth;
  final LocalVerificationRepository verification;
  final String username;
  final bool changePin;
  final bool asDialog;
  final bool requireCurrentVerification;
  final Future<void> Function(BuildContext)? onSaved;
  @override
  State<VerificationTypePage> createState() => _VerificationTypePageState();
}

class _VerificationTypePageState extends State<VerificationTypePage> {
  bool _busy = false;
  bool _failed = false;
  bool? _biometric;
  @override
  void initState() {
    super.initState();
    widget.verification.biometricsAvailable
        .then((available) {
          if (!mounted) return;
          setState(() => _biometric = available);
          if (widget.changePin) {
            _select(LocalVerificationMethod.pin, force: true);
          }
        })
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  Future<bool> _verifyCurrent() async {
    final method = widget.verification.method;
    if (method == LocalVerificationMethod.biometric) {
      return widget.verification.authenticate(
        AuthLocalizations.of(context).biometricReasonWithFace,
      );
    }
    final value = await showDialog<String>(
      context: context,
      builder: (context) =>
          _VerificationInputDialog(pin: method == LocalVerificationMethod.pin),
    );
    if (value == null || value.isEmpty) return false;
    if (method == LocalVerificationMethod.pin) {
      return widget.verification.verifyPin(value);
    }
    return await widget.auth.verifyCredentials(
      username: widget.username,
      password: value,
    ) is Success<void>;
  }

  Future<void> _select(
    LocalVerificationMethod method, {
    bool force = false,
  }) async {
    if (_busy || (!force && method == widget.verification.method)) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      if (widget.requireCurrentVerification && !await _verifyCurrent()) {
        if (mounted) setState(() => _failed = true);
        return;
      }
      if (!mounted) return;
      if (method == LocalVerificationMethod.pin) {
        final saved = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => PinCreatePage(verification: widget.verification),
          ),
        );
        if (saved != true) return;
      } else {
        final accepted = await widget.verification.authenticate(
          AuthLocalizations.of(context).biometricReasonWithFace,
        );
        if (!accepted) return;
        await widget.verification.saveBiometric();
      }
      if (mounted) {
        if (widget.onSaved case final saved?) {
          await saved(context);
        } else {
          Navigator.of(context).pop();
        }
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
    final content = SingleChildScrollView(
      padding: EdgeInsets.all(widget.asDialog ? AppSpacing.md : AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          _VerificationMethodOption(
            title: strings.pin,
            description: strings.pinDescription,
            selected: widget.verification.method == LocalVerificationMethod.pin,
            outlined: !widget.asDialog,
            onTap: _busy ? null : () => _select(LocalVerificationMethod.pin),
          ),
          if (_biometric == true)
            _VerificationMethodOption(
              title: strings.useBiometric,
              description: strings.biometricDescription,
              outlined: !widget.asDialog,
              selected:
                  widget.verification.method ==
                  LocalVerificationMethod.biometric,
              onTap: _busy
                  ? null
                  : () => _select(LocalVerificationMethod.biometric),
            ),
          if (_biometric == false)
            AppText(strings.noBiometricSensor, tone: AppTextTone.muted),
          if (_failed)
            AppText(strings.verificationSetupFailed, tone: AppTextTone.error),
          if (_busy)
            Center(child: CircularProgressIndicator(color: colors.primary)),
        ],
      ),
    );
    return PopScope(
      canPop: !_busy,
      child: widget.asDialog
          ? AppDialog(
              header: AppDialogHeader(
                title: strings.verificationType,
                onClose: () {
                  if (!_busy) Navigator.of(context).pop();
                },
              ),
              body: content,
            )
          : Scaffold(
              backgroundColor: colors.background,
              appBar: AppTopBar(title: strings.verificationType),
              body: content,
            ),
    );
  }
}

class _VerificationMethodOption extends StatelessWidget {
  const _VerificationMethodOption({
    required this.title,
    required this.description,
    required this.selected,
    required this.outlined,
    required this.onTap,
  });

  final String title;
  final String description;
  final bool selected;
  final bool outlined;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final content = Row(
      spacing: AppSpacing.md,
      children: [
        Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: selected ? colors.primary : colors.mutedForeground,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(title, variant: AppTextVariant.title),
              AppText(
                description,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            ],
          ),
        ),
      ],
    );
    return Semantics(
      selected: selected,
      child: outlined
          ? AppCard(onTap: onTap, child: content)
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: content,
              ),
            ),
    );
  }
}

class _VerificationInputDialog extends StatefulWidget {
  const _VerificationInputDialog({required this.pin});
  final bool pin;
  @override
  State<_VerificationInputDialog> createState() =>
      _VerificationInputDialogState();
}

class _VerificationInputDialogState extends State<_VerificationInputDialog> {
  final _input = TextEditingController();
  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    return AppDialog(
      maxWidth: 352,
      header: AppDialogHeader(
        title: widget.pin ? strings.enterPin : strings.password,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: AppTextFormField(
          controller: _input,
          label: widget.pin ? strings.pin : strings.password,
          obscureText: true,
          autofocus: true,
          keyboardType: widget.pin ? TextInputType.number : null,
          maxLength: widget.pin ? 6 : null,
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            Expanded(
              child: AppButton.neutralOutline(
                label: strings.cancel,
                compact: true,
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: AppButton.primary(
                label: strings.continueAction,
                compact: true,
                onPressed: () => Navigator.pop(context, _input.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
