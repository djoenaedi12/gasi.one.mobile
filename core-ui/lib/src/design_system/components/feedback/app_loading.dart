import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';
import '../../foundations/app_spacing.dart';
import '../../foundations/app_typography.dart';

/// Shared blocking loading overlay. No vendor types escape this bridge.
/// Mount [init] once in the application's MaterialApp.builder. Wrap operations
/// in [run], or pair [show] with [dismiss] for explicit lifecycle control.
abstract final class AppLoading {
  static int _running = 0;
  static Future<void>? _dismissing;

  static TransitionBuilder init() => (context, child) {
    final colors = context.appColors;
    EasyLoading.instance
      ..indicatorType = EasyLoadingIndicatorType.fadingCircle
      ..loadingStyle = EasyLoadingStyle.custom
      ..maskType = EasyLoadingMaskType.custom
      ..backgroundColor = colors.card
      ..indicatorColor = colors.primary
      ..progressColor = colors.primary
      ..textColor = colors.foreground
      ..textStyle = AppTypography.of(context).bodyMedium!
          .copyWith(color: colors.foreground)
      ..maskColor = Colors.black.withValues(alpha: 0.5)
      ..radius = AppRadius.md
      ..contentPadding = const EdgeInsets.all(AppSpacing.lg)
      ..textPadding = const EdgeInsets.only(top: AppSpacing.sm)
      ..userInteractions = false
      ..dismissOnTap = false;
    return EasyLoading.init()(context, child ?? const SizedBox.shrink());
  };

  static bool get isVisible => EasyLoading.isShow;

  static Future<void> show({String? status}) =>
      EasyLoading.show(status: status);

  static Future<void> dismiss() => EasyLoading.dismiss();

  /// Keeps the overlay visible until all overlapping operations finish.
  static Future<T> run<T>(
    Future<T> Function() operation, {
    String? status,
  }) async {
    final showOverlay = _running++ == 0;
    try {
      if (showOverlay) {
        if (_dismissing case final dismissing?) await dismissing;
        unawaited(show(status: status));
      }
      return await operation();
    } finally {
      if (--_running == 0) {
        final dismissing = dismiss();
        _dismissing = dismissing;
        try {
          await dismissing;
        } finally {
          _dismissing = null;
        }
      }
    }
  }
}
