import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/components/inputs/app_field_error.dart';
import 'package:gasione_core_ui/src/design_system/components/typography/app_label.dart';

import '../typography/app_text.dart';
import 'app_checkbox_theme.dart';

class AppCheckboxFormField extends StatelessWidget {
  const AppCheckboxFormField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.helperText,
    this.helperMaxLines,
    this.tooltip,
    this.enabled = true,
    this.compact = false,
    this.requiredIndicator = false,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? subtitle;
  final String? helperText;
  final int? helperMaxLines;
  final String? tooltip;
  final bool enabled;
  final bool compact;
  final bool requiredIndicator;
  final FormFieldValidator<bool>? validator;
  final AutovalidateMode autovalidateMode;

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      key: ValueKey(value),
      initialValue: value,
      enabled: enabled,
      validator: validator,
      autovalidateMode: autovalidateMode,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCheckboxTheme(
              hasError: field.hasError,
              child: CheckboxListTile(
                value: field.value ?? false,
                dense: compact,
                visualDensity: compact ? VisualDensity.compact : null,
                isError: field.hasError,
                enabled: enabled && onChanged != null,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: AppLabel(
                  text: label,
                  requiredIndicator: requiredIndicator,
                  tooltip: tooltip,
                ),
                subtitle: subtitle == null
                    ? null
                    : AppText(
                        subtitle!,
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                onChanged: enabled && onChanged != null
                    ? (nextValue) {
                        final resolvedValue = nextValue ?? false;
                        field.didChange(resolvedValue);
                        onChanged!(resolvedValue);
                      }
                    : null,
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
