import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/components/inputs/app_choice_option.dart';
import 'package:gasione_core_ui/src/design_system/components/inputs/app_field_error.dart';
import 'package:gasione_core_ui/src/design_system/components/typography/app_label.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_spacing.dart';

import '../../foundations/app_colors.dart';
import '../typography/app_text.dart';

class AppRadioGroup<T> extends StatelessWidget {
  const AppRadioGroup({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.onReselected,
    this.helperText,
    this.helperMaxLines,
    this.tooltip,
    this.labelVisible = true,
    this.enabled = true,
    this.compact = false,
    this.requiredIndicator = false,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    super.key,
  });

  final String label;
  final T? value;
  final List<AppChoiceOption<T>> options;
  final ValueChanged<T?>? onChanged;

  /// Invoked when the selected option is tapped again.
  final ValueChanged<T>? onReselected;
  final String? helperText;
  final int? helperMaxLines;
  final String? tooltip;
  final bool labelVisible;
  final bool enabled;
  final bool compact;
  final bool requiredIndicator;
  final FormFieldValidator<T>? validator;
  final AutovalidateMode autovalidateMode;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return FormField<T>(
      key: ValueKey(value),
      initialValue: value,
      enabled: enabled,
      validator: validator,
      autovalidateMode: autovalidateMode,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (labelVisible) ...[
              AppLabel(
                text: label,
                requiredIndicator: requiredIndicator,
                tooltip: tooltip,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            RadioGroup<T>(
              groupValue: field.value,
              onChanged: (nextValue) {
                if (!enabled || onChanged == null) {
                  return;
                }
                if (nextValue == null && onReselected != null) {
                  if (field.value case final selected?) onReselected!(selected);
                  return;
                }
                field.didChange(nextValue);
                onChanged!(nextValue);
              },
              child: Column(
                children: [
                  for (final option in options)
                    RadioListTile<T>(
                      value: option.value,
                      toggleable: onReselected != null,
                      dense: compact,
                      visualDensity: compact ? VisualDensity.compact : null,
                      activeColor: colors.primary,
                      fillColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.disabled)) {
                          return colors.border;
                        }
                        if (field.hasError) return colors.destructiveText;
                        return states.contains(WidgetState.selected)
                            ? colors.primary
                            : colors.mutedForeground;
                      }),
                      enabled: enabled && option.enabled && onChanged != null,
                      contentPadding: EdgeInsets.zero,
                      title: AppText(option.label),
                      secondary: option.icon == null
                          ? null
                          : Icon(option.icon, color: colors.mutedForeground),
                    ),
                ],
              ),
            ),
            if (helperText case final String helper)
              AppFieldHelper(helper, maxLines: helperMaxLines),
            if (field.errorText case final String error) AppFieldError(error),
          ],
        );
      },
    );
  }
}
