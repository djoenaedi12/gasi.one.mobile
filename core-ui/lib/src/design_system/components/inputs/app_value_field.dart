import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_spacing.dart';
import '../typography/app_label.dart';
import 'app_input_style.dart';

class AppValueField extends StatelessWidget {
  const AppValueField({
    required this.label,
    required this.value,
    this.helperText,
    this.helperMaxLines,
    this.tooltip,
    this.trailing,
    this.enabled = true,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final String value;
  final String? helperText;
  final int? helperMaxLines;
  final String? tooltip;
  final Widget? trailing;
  final bool enabled;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppLabel(text: label, tooltip: tooltip),
        const SizedBox(height: AppSpacing.xs),
        InputDecorator(
          baseStyle: AppInputStyle.textStyle(context, enabled: enabled),
          decoration: InputDecoration(
            enabled: enabled,
            fillColor: enabled ? null : context.appColors.background,
            helperText: helperText,
            helperMaxLines: helperMaxLines,
            suffixIcon: trailing == null
                ? null
                : Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.xs,
                    ),
                    child: trailing,
                  ),
          ).applyDefaults(AppInputStyle.decoration(context)),
          child: Text(
            value,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: AppInputStyle.textStyle(context, enabled: enabled),
          ),
        ),
      ],
    );
  }
}
