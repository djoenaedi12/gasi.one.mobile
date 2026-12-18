import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_semantic_colors.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_typography.dart';

enum AppTextVariant {
  display,
  headingLarge,
  headingMedium,
  headingSmall,
  titleLarge,
  title,
  body,
  bodySmall,
  label,
  caption,
}

enum AppTextTone {
  standard,
  muted,
  primary,
  success,
  warning,
  info,
  error,
  inverse,
}

/// Design-system text that resolves typography and color from the active theme.
///
/// Consumers choose semantic variants instead of supplying a [TextStyle] or
/// raw [Color], keeping visual decisions inside the design system.
class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    this.variant = AppTextVariant.body,
    this.tone = AppTextTone.standard,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    super.key,
  });

  final String data;
  final AppTextVariant variant;
  final AppTextTone tone;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(AppTypography.of(context))
        .copyWith(color: _colorFor(context, context.appColors));

    return Text(
      data,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }

  TextStyle _styleFor(TextTheme textTheme) {
    return switch (variant) {
      AppTextVariant.display => textTheme.displaySmall!,
      AppTextVariant.headingLarge => textTheme.headlineLarge!,
      AppTextVariant.headingMedium => textTheme.headlineMedium!,
      AppTextVariant.headingSmall => textTheme.headlineSmall!,
      AppTextVariant.titleLarge => textTheme.titleLarge!,
      AppTextVariant.title => textTheme.titleMedium!,
      AppTextVariant.body => textTheme.bodyMedium!,
      AppTextVariant.bodySmall => textTheme.bodySmall!,
      AppTextVariant.label => textTheme.labelLarge!,
      AppTextVariant.caption => textTheme.labelSmall!,
    };
  }

  Color _colorFor(BuildContext context, AppPalette colors) {
    return switch (tone) {
      AppTextTone.standard => colors.foreground,
      AppTextTone.muted => colors.mutedForeground,
      AppTextTone.primary => colors.primary,
      AppTextTone.success => context.semanticColors.onSuccessContainer,
      AppTextTone.warning => context.semanticColors.onWarningContainer,
      AppTextTone.info => context.semanticColors.onInfoContainer,
      AppTextTone.error => colors.destructiveText,
      AppTextTone.inverse => colors.background,
    };
  }
}
