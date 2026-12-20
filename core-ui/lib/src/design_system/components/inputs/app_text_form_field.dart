import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gasione_core_ui/src/design_system/components/inputs/app_field_error.dart';
import 'package:gasione_core_ui/src/design_system/components/typography/app_label.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_spacing.dart';

import '../../foundations/app_colors.dart';
import 'app_input_style.dart';

class AppTextFormField extends StatelessWidget {
  const AppTextFormField({
    this.controller,
    this.initialValue,
    required this.label,
    this.hint,
    this.helperText,
    this.helperMaxLines,
    this.tooltip,
    this.labelAbove = true,
    this.labelVisible = true,
    this.requiredIndicator = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
    this.autofillHints,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.validator,
    this.errorText,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.onChanged,
    this.onSaved,
    this.onFieldSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.labelTrailing,
    this.prefixText,
    this.minLines = 1,
    this.maxLines = 1,
    this.maxLength,
    super.key,
  }) : assert(controller == null || initialValue == null);

  final TextEditingController? controller;
  final String? initialValue;
  final String label;
  final String? hint;
  final String? helperText;
  final int? helperMaxLines;
  final String? tooltip;
  final bool labelAbove;
  final bool labelVisible;
  final bool requiredIndicator;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final String? errorText;
  final AutovalidateMode autovalidateMode;
  final ValueChanged<String>? onChanged;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onFieldSubmitted;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? labelTrailing;
  final String? prefixText;
  final int minLines;
  final int maxLines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final decoration = AppInputStyle.decoration(context);
    final field = TextFormField(
      controller: controller,
      initialValue: initialValue,
      style: AppInputStyle.textStyle(context, enabled: enabled),
      cursorColor: context.appColors.ring,
      cursorErrorColor: context.appColors.destructiveText,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      focusNode: focusNode,
      autofillHints: autofillHints,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      validator: validator,
      forceErrorText: errorText,
      errorBuilder: (_, errorText) => AppInputDecorationError(
        errorText,
        helperText: helperText,
        helperMaxLines: helperMaxLines,
      ),
      autovalidateMode: autovalidateMode,
      onChanged: onChanged,
      onSaved: onSaved,
      onFieldSubmitted: onFieldSubmitted,
      minLines: obscureText ? 1 : minLines,
      maxLines: obscureText ? 1 : maxLines,
      maxLength: maxLength,
      // Keep the native length limit without combining its intrinsic error
      // with the custom validation error widget for an overlong saved value.
      buildCounter: maxLength == null
          ? null
          : (
              context, {
              required currentLength,
              required maxLength,
              required isFocused,
            }) {
              final hasLimit = maxLength != null && maxLength > 0;
              final remaining = hasLimit ? maxLength - currentLength : null;
              return Text(
                hasLimit ? '$currentLength/$maxLength' : '$currentLength',
                style: remaining != null && remaining < 0
                    ? decoration.errorStyle
                    : decoration.counterStyle,
                semanticsLabel: remaining == null
                    ? null
                    : MaterialLocalizations.of(context)
                          .remainingTextFieldCharacterCount(
                            remaining.clamp(0, maxLength!),
                          ),
              );
            },
      decoration: InputDecoration(
        label: labelAbove || !labelVisible
            ? null
            : AppLabel(
                text: label,
                requiredIndicator: requiredIndicator,
                tooltip: tooltip,
              ),
        hintText: hint,
        helperText: helperText,
        helperMaxLines: helperMaxLines,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        prefixText: prefixText,
      ).applyDefaults(decoration),
    );

    if (!labelVisible) {
      return Semantics(label: label, textField: true, child: field);
    }
    if (!labelAbove) {
      return field;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppLabel(
                text: label,
                requiredIndicator: requiredIndicator,
                tooltip: tooltip,
              ),
            ),
            ?labelTrailing,
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        field,
      ],
    );
  }
}
