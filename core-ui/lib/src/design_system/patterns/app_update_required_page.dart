import 'package:flutter/material.dart';

import '../../localization/l10n/app_localizations.dart';
import '../components/buttons/app_button.dart';
import '../components/typography/app_text.dart';
import '../foundations/app_colors.dart';
import '../foundations/app_radius.dart';
import '../foundations/app_spacing.dart';

/// Blocks application access until the installed application is updated.
///
/// Version discovery and store launching remain responsibilities of the host.
class AppUpdateRequiredPage extends StatelessWidget {
  const AppUpdateRequiredPage({
    super.key,
    required this.installedVersion,
    required this.minimumVersion,
    required this.onUpdateNow,
  });

  final String installedVersion;
  final String minimumVersion;
  final VoidCallback onUpdateNow;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = context.appColors;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.lg,
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight:
                                      (constraints.maxHeight -
                                              (AppSpacing.lg * 2))
                                          .clamp(0, double.infinity),
                                ),
                                child: Center(
                                  child: Column(
                                    key: const Key('update-required-content'),
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Center(
                                        child: Container(
                                          key: const Key(
                                            'update-required-icon-container',
                                          ),
                                          width: 68,
                                          height: 68,
                                          decoration: BoxDecoration(
                                            color: colors.secondary,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.xl,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.download_rounded,
                                            color: colors.primary,
                                            size: 30,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        height: AppSpacing.md + AppSpacing.xxs,
                                      ),
                                      AppText(
                                        strings.updateRequiredTitle,
                                        textAlign: TextAlign.center,
                                        variant: AppTextVariant.titleLarge,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      AppText(
                                        strings.updateRequiredMessage,
                                        textAlign: TextAlign.center,
                                        tone: AppTextTone.muted,
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      _VersionRow(
                                        label: strings.yourApplicationVersion,
                                        value: installedVersion,
                                      ),
                                      _VersionRow(
                                        label:
                                            strings.minimumApplicationVersion,
                                        value: minimumVersion,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                      ),
                    ),
                    AppButton.primary(
                      label: strings.updateApplicationNow,
                      onPressed: onUpdateNow,
                      expand: true,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppText(
                      strings.appCopyright(DateTime.now().year),
                      textAlign: TextAlign.center,
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VersionRow extends StatelessWidget {
  const _VersionRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Expanded(child: AppText(label)),
        const SizedBox(width: AppSpacing.md),
        AppText(value, tone: AppTextTone.muted),
      ],
    ),
  );
}
