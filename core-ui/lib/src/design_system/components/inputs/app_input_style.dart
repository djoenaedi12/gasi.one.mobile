import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';
import '../../foundations/app_spacing.dart';
import '../../foundations/app_typography.dart';

/// Shared visual rules for design-system inputs, independent of the host theme.
abstract final class AppInputStyle {
  static const gapPadding = AppSpacing.xxs;

  static const contentPadding = EdgeInsetsDirectional.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.sm,
  );

  static TextStyle textStyle(BuildContext context, {bool enabled = true}) =>
      AppTypography.of(context).bodyLarge!.copyWith(
        color: enabled
            ? context.appColors.foreground
            : context.appColors.mutedForeground,
      );

  static InputDecorationThemeData decoration(BuildContext context) {
    final colors = context.appColors;
    OutlineInputBorder border(Color color, {double width = 1}) =>
        OutlineInputBorder(
          gapPadding: gapPadding,
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationThemeData(
      filled: true,
      fillColor: colors.card,
      isDense: false,
      contentPadding: contentPadding,
      labelStyle: AppTypography.of(context).labelLarge!
          .copyWith(color: colors.foreground),
      floatingLabelStyle: AppTypography.of(context).labelLarge!
          .copyWith(color: colors.foreground),
      hintStyle: AppTypography.of(context).bodyLarge!
          .copyWith(color: colors.subtleForeground),
      prefixStyle: textStyle(context),
      suffixStyle: textStyle(context),
      helperStyle: AppTypography.of(context).bodySmall!
          .copyWith(color: colors.mutedForeground),
      counterStyle: AppTypography.of(context).bodySmall!
          .copyWith(color: colors.mutedForeground),
      errorStyle: AppTypography.of(context).bodySmall!
          .copyWith(color: colors.destructiveText),
      prefixIconColor: colors.mutedForeground,
      suffixIconColor: colors.mutedForeground,
      border: border(colors.border),
      enabledBorder: border(colors.border, width: 0.5),
      focusedBorder: border(colors.ring),
      disabledBorder: border(colors.border),
      errorBorder: border(colors.destructiveText, width: 0.5),
      focusedErrorBorder: border(colors.destructiveText, width: 1.5),
    );
  }
}
