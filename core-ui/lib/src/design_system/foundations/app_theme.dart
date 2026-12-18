import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_semantic_colors.dart';

/// Application color scheme. Shared components own their visual defaults.
abstract final class AppTheme {
  static ThemeData light() => _build(AppColors.light);
  static ThemeData dark() => _build(AppColors.dark);

  static ThemeData _build(AppPalette palette) => ThemeData(
    useMaterial3: false,
    colorScheme: palette.colorScheme,
    primaryColor: palette.primary,
    scaffoldBackgroundColor: palette.background,
    dividerColor: palette.border,
    dialogTheme: const DialogThemeData(barrierColor: AppColors.scrim),
    bottomSheetTheme: const BottomSheetThemeData(
      modalBarrierColor: AppColors.scrim,
    ),
    extensions: [AppSemanticColors.fromPalette(palette)],
  );
}
