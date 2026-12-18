import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_error_dialog.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';
import '../../domain/local_verification_repository.dart';
import 'pin_create_page.dart';

final class VerificationSetupPage extends StatefulWidget {
  const VerificationSetupPage({
    super.key,
    required this.verification,
    required this.onCompleted,
  });
  final LocalVerificationRepository verification;
  final Future<void> Function(BuildContext) onCompleted;
  @override
  State<VerificationSetupPage> createState() => _VerificationSetupPageState();
}

final class _VerificationSetupPageState extends State<VerificationSetupPage> {
  bool _busy = false;
  bool _failed = false;
  bool? _sensor;
  @override
  void initState() {
    super.initState();
    _loadSensor();
  }

  Future<void> _loadSensor() async {
    try {
      final sensor = await widget.verification.biometricsAvailable;
      if (!mounted) return;
      setState(() => _sensor = sensor);
    } catch (_) {
      if (mounted) {
        setState(() => _failed = true);
        await showPreHomeErrorDialog(
          context,
          message: AuthLocalizations.of(context).verificationSetupFailed,
        );
      }
    }
  }

  Future<void> _run(
    Future<void> Function() operation, {
    bool showLoading = true,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    if (showLoading) {
      AppLoading.show(status: AppLocalizations.of(context).loading);
    }
    var failed = false;
    try {
      await operation();
    } catch (_) {
      failed = true;
      if (mounted) setState(() => _failed = true);
    } finally {
      if (showLoading) await AppLoading.dismiss();
      if (mounted) setState(() => _busy = false);
    }
    if (failed && mounted) {
      await showPreHomeErrorDialog(
        context,
        message: AuthLocalizations.of(context).verificationSetupFailed,
      );
    }
  }

  Future<void> _pin() => _run(() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PinCreatePage(verification: widget.verification),
      ),
    );
    if (saved == true && mounted) await widget.onCompleted(context);
  }, showLoading: false);

  Future<void> _biometric() => _run(() async {
    final accepted = await widget.verification.authenticate(
      AuthLocalizations.of(context).biometricReasonWithFace,
    );
    if (!accepted) return;
    await widget.verification.saveBiometric();
    if (mounted) await widget.onCompleted(context);
  });
  @override
  Widget build(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: PreHomeScaffold(
        busy: _busy,
        showHeader: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xl * 2),
            const Align(
              child: AppIconTile(
                icon: Icons.fingerprint,
                size: 76,
                iconSize: 30,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppText(
              strings.setupVerification,
              textAlign: TextAlign.center,
              variant: AppTextVariant.headingSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppText(
              strings.setupVerificationDescription,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            _VerificationOption(
              icon: Icons.lock_outline,
              title: strings.usePin,
              description: strings.pinDescription,
              enabled: !_busy,
              onTap: _pin,
            ),
            if (_sensor == true) ...[
              const SizedBox(height: AppSpacing.sm),
              _VerificationOption(
                icon: Icons.fingerprint,
                title: strings.useBiometric,
                description: strings.biometricDescription,
                enabled: !_busy,
                onTap: _biometric,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppButton.ghost(
              label: strings.skipVerification,
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                      await widget.verification.skip();
                      if (context.mounted) await widget.onCompleted(context);
                    }),
            ),
            if (_sensor == null && _failed)
              AppButton.link(label: strings.tryAgain, onPressed: _loadSensor),
          ],
        ),
      ),
    );
  }
}

class _VerificationOption extends StatelessWidget {
  const _VerificationOption({
    required this.icon,
    required this.title,
    required this.description,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      onTap: enabled ? onTap : null,
      child: Row(
        children: [
          Icon(icon, color: colors.primary, size: 24),
          const SizedBox(width: AppSpacing.md),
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
      ),
    );
  }
}
