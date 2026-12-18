import 'package:flutter/material.dart';

import '../../localization/l10n/app_localizations.dart';
import '../components/branding/app_brand_mark.dart';
import '../components/buttons/app_button.dart';
import '../components/typography/app_text.dart';
import '../foundations/app_colors.dart';
import '../foundations/app_radius.dart';
import '../foundations/app_spacing.dart';

/// Shared Welcome presentation while services or the session are prepared.
/// Loading and failure use the same branding; the host owns work and timing.
class AppSplashPage extends StatelessWidget {
  const AppSplashPage.loading({super.key, this.version})
    : failureMessage = null,
      onRetry = null;

  const AppSplashPage.failure({
    super.key,
    this.version,
    this.failureMessage,
    required VoidCallback this.onRetry,
  });

  /// Metadata can arrive after initialization starts; omit it until available.
  final String? version;
  final String? failureMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md + AppSpacing.xxs,
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppBrandMark(size: 200),
                        const SizedBox(height: AppSpacing.xl + AppSpacing.lg),
                        if (onRetry == null) ...[
                          SizedBox(
                            width: 140,
                            child: LinearProgressIndicator(
                              minHeight: AppSpacing.xxs,
                              color: colors.primary,
                              backgroundColor: colors.muted,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              semanticsLabel: strings.preparingApp,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppText(
                            strings.preparingApp,
                            textAlign: TextAlign.center,
                            tone: AppTextTone.muted,
                          ),
                        ] else ...[
                          Semantics(
                            liveRegion: true,
                            child: AppText(
                              failureMessage ?? strings.appPreparationFailed,
                              textAlign: TextAlign.center,
                              tone: AppTextTone.error,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppButton.primary(
                            label: strings.retry,
                            onPressed: onRetry,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (version != null) ...[
                AppText(
                  strings.appVersion(version!),
                  variant: AppTextVariant.caption,
                  textAlign: TextAlign.center,
                  tone: AppTextTone.muted,
                ),
                const SizedBox(height: AppSpacing.xxs),
              ],
              AppText(
                strings.appCopyright(DateTime.now().year),
                textAlign: TextAlign.center,
                tone: AppTextTone.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
