import 'package:flutter/material.dart';

import 'package:gasione_core_ui/gasione_core_ui.dart';

/// Shared Pre-Home layout from the supplied mobile prototype.
class PreHomeScaffold extends StatelessWidget {
  const PreHomeScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.onLanguageChanged,
    this.busy = false,
    this.showHeader = true,
    this.centerContent = false,
  });
  final Widget child;
  final PreferredSizeWidget? appBar;
  final Future<void> Function(String)? onLanguageChanged;
  final bool busy;
  final bool showHeader;
  final bool centerContent;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = context.appColors;
    final centered = centerContent && !showHeader;
    final footer = AppText(
      strings.appCopyright(DateTime.now().year),
      textAlign: TextAlign.center,
      variant: AppTextVariant.bodySmall,
      tone: AppTextTone.muted,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showHeader) ...[
          Row(
            children: [
              const AppBrandMark(),
              const Spacer(),
              if (onLanguageChanged != null)
                AppSegmentedControl<String>(
                  value: Localizations.localeOf(context).languageCode,
                  options: const {'en': 'EN', 'id': 'ID'},
                  enabled: !busy,
                  onChanged: onLanguageChanged,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl + AppSpacing.xs),
        ],
        child,
      ],
    );
    return Scaffold(
      backgroundColor: colors.background,
      appBar: appBar,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.lg,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 440,
                  minHeight: (constraints.maxHeight - (AppSpacing.lg * 2))
                      .clamp(0, double.infinity),
                ),
                child: centered
                    ? IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Spacer(),
                            content,
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.sm,
                                  ),
                                  child: footer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          content,
                          Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.xl + AppSpacing.xs,
                            ),
                            child: footer,
                          ),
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
