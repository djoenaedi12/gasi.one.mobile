import 'package:flutter/material.dart';

/// Shared color roles aligned with the GASI One prototype.
/// Components consume the active [AppPalette] through `context.appColors`.
abstract final class AppColors {
  static const scrim = Color(0x730F172A);
  static const tooltipIcon = Color(0xFF9E9E9E);

  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFF6F8FB),
    foreground: Color(0xFF0F172A),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF0F172A),
    popover: Color(0xFFFFFFFF),
    popoverForeground: Color(0xFF0F172A),
    primary: Color(0xFF0072CE),
    primaryForeground: Color(0xFFFFFFFF),
    secondary: Color(0xFFE5F0F9),
    secondaryForeground: Color(0xFF005396),
    surface: Color(0xFFDBE2EA),
    surfaceForeground: Color(0xFF0F172A),
    neutral: Color(0xFFFFFFFF),
    neutralForeground: Color(0xFF0F172A),
    muted: Color(0xFFDBE2EA),
    mutedForeground: Color(0xFF475569),
    subtleForeground: Color(0xFF5F6B7A),
    accent: Color(0xFFE5F0F9),
    accentForeground: Color(0xFF005396),
    success: Color(0xFF0CE956),
    successForeground: Color(0xFF052E16),
    successText: Color(0xFF0A7C39),
    successSoft: Color(0xFFE3FBEC),
    warning: Color(0xFFEEBD2B),
    warningForeground: Color(0xFF422006),
    warningText: Color(0xFF7D5C00),
    warningSoft: Color(0xFFFDF5E2),
    info: Color(0xFF71A8F4),
    infoForeground: Color(0xFF0F172A),
    infoText: Color(0xFF1D5FB8),
    infoSoft: Color(0xFFE9F1FD),
    destructive: Color(0xFFEF0619),
    destructiveForeground: Color(0xFFFFFFFF),
    destructiveText: Color(0xFFD3040F),
    destructiveSoft: Color(0xFFFDE8E9),
    link: Color(0xFF0072CE),
    border: Color(0xFFDBE2EA),
    borderSubtle: Color(0xFFEBEFF4),
    input: Color(0xFFC0CAD7),
    ring: Color(0xFF0072CE),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF0B1220),
    foreground: Color(0xFFF1F5F9),
    card: Color(0xFF1B2739),
    cardForeground: Color(0xFFF1F5F9),
    popover: Color(0xFF243248),
    popoverForeground: Color(0xFFF1F5F9),
    primary: Color(0xFF6E93FF),
    primaryForeground: Color(0xFF0F172A),
    secondary: Color(0xFF1B2A49),
    secondaryForeground: Color(0xFFC6D6FF),
    surface: Color(0xFF2A3A52),
    surfaceForeground: Color(0xFFF1F5F9),
    neutral: Color(0xFF0B1220),
    neutralForeground: Color(0xFFF1F5F9),
    muted: Color(0xFF2A3A52),
    mutedForeground: Color(0xFFC2CDDC),
    subtleForeground: Color(0xFF8B99AD),
    accent: Color(0xFF1B2A49),
    accentForeground: Color(0xFFC6D6FF),
    success: Color(0xFF42FF82),
    successForeground: Color(0xFF052E16),
    successText: Color(0xFF42FF82),
    successSoft: Color(0xFF123A22),
    warning: Color(0xFFFBD76A),
    warningForeground: Color(0xFF422006),
    warningText: Color(0xFFFBD76A),
    warningSoft: Color(0xFF3A2E12),
    info: Color(0xFF69A7FC),
    infoForeground: Color(0xFF0F172A),
    infoText: Color(0xFF69A7FC),
    infoSoft: Color(0xFF16294A),
    destructive: Color(0xFFFF4252),
    destructiveForeground: Color(0xFFFFFFFF),
    destructiveText: Color(0xFFFF4252),
    destructiveSoft: Color(0xFF3E1A1E),
    link: Color(0xFF6E93FF),
    border: Color(0xFF36465F),
    borderSubtle: Color(0xFF2B3A52),
    input: Color(0xFF4A5B77),
    ring: Color(0xFF6E93FF),
  );
}

/// The web semantic role names remain recognizable across both codebases.
@immutable
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.surface,
    required this.surfaceForeground,
    required this.neutral,
    required this.neutralForeground,
    required this.muted,
    required this.mutedForeground,
    required this.subtleForeground,
    required this.accent,
    required this.accentForeground,
    required this.success,
    required this.successForeground,
    required this.successText,
    required this.successSoft,
    required this.warning,
    required this.warningForeground,
    required this.warningText,
    required this.warningSoft,
    required this.info,
    required this.infoForeground,
    required this.infoText,
    required this.infoSoft,
    required this.destructive,
    required this.destructiveForeground,
    required this.destructiveText,
    required this.destructiveSoft,
    required this.link,
    required this.border,
    required this.borderSubtle,
    required this.input,
    required this.ring,
  });

  /// Maps tokens for native Material widgets; component styles live in components.
  ColorScheme get colorScheme => ColorScheme(
    brightness: brightness,
    primary: primary,
    onPrimary: primaryForeground,
    primaryContainer: accent,
    onPrimaryContainer: accentForeground,
    secondary: secondary,
    onSecondary: secondaryForeground,
    secondaryContainer: secondary,
    onSecondaryContainer: secondaryForeground,
    tertiary: info,
    onTertiary: infoForeground,
    tertiaryContainer: infoSoft,
    onTertiaryContainer: infoText,
    error: destructive,
    onError: destructiveForeground,
    errorContainer: destructiveSoft,
    onErrorContainer: destructiveText,
    surface: background,
    onSurface: foreground,
    surfaceContainerLowest: card,
    surfaceContainerLow: card,
    surfaceContainer: surface,
    surfaceContainerHigh: muted,
    onSurfaceVariant: mutedForeground,
    outline: input,
    outlineVariant: border,
    inverseSurface: foreground,
    onInverseSurface: background,
    inversePrimary: primary,
    surfaceTint: primary,
  );

  final Brightness brightness;
  final Color background;
  final Color foreground;
  final Color card;
  final Color cardForeground;
  final Color popover;
  final Color popoverForeground;
  final Color primary;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryForeground;
  final Color surface;
  final Color surfaceForeground;
  final Color neutral;
  final Color neutralForeground;
  final Color muted;
  final Color mutedForeground;
  final Color subtleForeground;
  final Color accent;
  final Color accentForeground;
  final Color success;
  final Color successForeground;
  final Color successText;
  final Color successSoft;
  final Color warning;
  final Color warningForeground;
  final Color warningText;
  final Color warningSoft;
  final Color info;
  final Color infoForeground;
  final Color infoText;
  final Color infoSoft;
  final Color destructive;
  final Color destructiveForeground;
  final Color destructiveText;
  final Color destructiveSoft;
  final Color link;
  final Color border;
  final Color borderSubtle;
  final Color input;
  final Color ring;
}

/// Resolves the shared palette from the active Flutter theme.
extension AppPaletteBuildContext on BuildContext {
  AppPalette get appColors => Theme.of(this).brightness == Brightness.dark
      ? AppColors.dark
      : AppColors.light;
}
