import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

/// TRANSITION[LEGACY-THEME]: defaults retained for EPC's native widgets.
class LegacyTheme extends StatelessWidget {
  const LegacyTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Theme(data: apply(Theme.of(context)), child: child);

  static ThemeData apply(ThemeData base) {
    final palette = base.brightness == Brightness.dark
        ? AppColors.dark
        : AppColors.light;
    final typography = base.textTheme;
    final textTheme = typography.copyWith(
      titleLarge: typography.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      // Material 2 uses titleMedium as the default editable text style.
      titleMedium: typography.titleMedium?.copyWith(
        fontWeight: FontWeight.w400,
      ),
      labelLarge: typography.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
    return base.copyWith(
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: palette.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.popover,
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w400,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: UnderlineInputBorder(),
      ),
    );
  }
}
