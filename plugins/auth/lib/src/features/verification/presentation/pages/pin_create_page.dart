import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import '../../domain/local_verification_repository.dart';

class PinCreatePage extends StatefulWidget {
  const PinCreatePage({super.key, required this.verification});
  final LocalVerificationRepository verification;
  @override
  State<PinCreatePage> createState() => _PinCreatePageState();
}

class _PinCreatePageState extends State<PinCreatePage> {
  String _pin = '';
  String? _first;
  bool _mismatch = false;
  bool _failed = false;
  bool _busy = false;
  void _back() {
    if (_busy) return;
    if (_first != null) {
      setState(() {
        _first = null;
        _pin = '';
        _mismatch = false;
      });
    } else {
      Navigator.of(context).pop(false);
    }
  }

  Future<void> _digit(String digit) async {
    if (_busy || _pin.length >= 6) return;
    setState(() {
      _pin += digit;
      _mismatch = false;
      _failed = false;
    });
    if (_pin.length < 6) return;
    if (_first == null) {
      setState(() {
        _first = _pin;
        _pin = '';
      });
      return;
    }
    if (_pin != _first) {
      setState(() {
        _pin = '';
        _mismatch = true;
      });
      return;
    }
    setState(() => _busy = true);
    AppLoading.show(status: AppLocalizations.of(context).loading);
    try {
      await widget.verification.savePin(_pin);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _pin = '';
          _failed = true;
        });
      }
    } finally {
      await AppLoading.dismiss();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    final confirming = _first != null;
    return PopScope(
      canPop: !_busy && _first == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: PreHomeScaffold(
        busy: _busy,
        showHeader: false,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AppIconButton.ghost(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: _busy ? null : _back,
                icon: Icons.chevron_left,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const AppIconTile(icon: Icons.lock_outline),
            const SizedBox(height: AppSpacing.lg),
            AppText(
              confirming ? strings.confirmYourPin : strings.createPin,
              textAlign: TextAlign.center,
              variant: AppTextVariant.headingSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            if (!confirming) ...[
              AppText(
                strings.createPinReady,
                textAlign: TextAlign.center,
                tone: AppTextTone.muted,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppText(
              confirming
                  ? strings.confirmPinDescription
                  : strings.createPinDescription,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppPinDots(filledCount: _pin.length),
            if (_mismatch || _failed)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: AppText(
                  _mismatch
                      ? strings.pinMismatch
                      : strings.verificationSetupFailed,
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
          ],
        ),
      ),
    );
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }
}
