import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../typography/app_label.dart';
import '../typography/app_text.dart';
import 'app_field_error.dart';

class AppSwitch extends StatelessWidget {
  const AppSwitch({
    required this.value,
    required this.onChanged,
    this.label,
    this.subtitle,
    this.helperText,
    this.helperMaxLines,
    this.tooltip,
    this.enabled = true,
    super.key,
  }) : assert(label != null || subtitle == null),
       assert(label != null || tooltip == null);

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? subtitle;
  final String? helperText;
  final int? helperMaxLines;
  final String? tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final callback = enabled ? onChanged : null;

    if (label == null) {
      final control = _switch(context, callback);
      if (helperText == null) return control;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          control,
          AppFieldHelper(helperText!, maxLines: helperMaxLines),
        ],
      );
    }

    final control = SwitchListTile(
      value: value,
      onChanged: callback,
      contentPadding: EdgeInsets.zero,
      title: AppLabel(text: label!, tooltip: tooltip),
      subtitle: subtitle == null
          ? null
          : AppText(
              subtitle!,
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
            ),
      thumbColor: _thumbColor(context),
      trackColor: _trackColor(context),
      trackOutlineColor: _trackOutlineColor(context),
    );
    if (helperText == null) return control;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        control,
        AppFieldHelper(helperText!, maxLines: helperMaxLines),
      ],
    );
  }

  Switch _switch(BuildContext context, ValueChanged<bool>? callback) => Switch(
    value: value,
    onChanged: callback,
    thumbColor: _thumbColor(context),
    trackColor: _trackColor(context),
    trackOutlineColor: _trackOutlineColor(context),
  );

  WidgetStateProperty<Color?> _thumbColor(BuildContext context) {
    final colors = context.appColors;
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return colors.mutedForeground.withValues(alpha: 0.55);
      }
      if (states.contains(WidgetState.selected)) {
        return colors.primaryForeground;
      }
      return colors.brightness == Brightness.dark
          ? colors.mutedForeground
          : colors.card;
    });
  }

  WidgetStateProperty<Color?> _trackColor(BuildContext context) {
    final colors = context.appColors;
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return colors.muted;
      return states.contains(WidgetState.selected)
          ? colors.primary
          : colors.surface;
    });
  }

  WidgetStateProperty<Color?> _trackOutlineColor(BuildContext context) {
    final colors = context.appColors;
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return colors.border;
      return states.contains(WidgetState.selected)
          ? Colors.transparent
          : colors.input;
    });
  }
}
