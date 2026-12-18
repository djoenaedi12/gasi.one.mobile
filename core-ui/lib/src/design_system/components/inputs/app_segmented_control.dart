import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';
import '../../foundations/app_spacing.dart';
import '../../foundations/app_typography.dart';
import '../typography/app_label.dart';
import 'app_field_error.dart';

class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.value,
    required this.options,
    required this.onChanged,
    this.label,
    this.requiredIndicator = false,
    this.helperText,
    this.helperMaxLines,
    this.tooltip,
    this.enabled = true,
    super.key,
  }) : assert(label != null || tooltip == null);

  final T value;
  final Map<T, String> options;
  final ValueChanged<T>? onChanged;
  final String? label;
  final bool requiredIndicator;
  final String? helperText;
  final int? helperMaxLines;
  final String? tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    assert(options.isNotEmpty, 'At least one option is required.');
    assert(options.containsKey(value), 'The selected value must be an option.');

    final colors = context.appColors;
    final canChange = enabled && onChanged != null;

    final control = Opacity(
      opacity: canChange ? 1 : 0.6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: colors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.controlInset),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, option) in options.entries.indexed) ...[
                if (index > 0) const SizedBox(width: AppSpacing.xxs),
                _Segment<T>(
                  value: option.key,
                  label: option.value,
                  selected: option.key == value,
                  enabled: canChange,
                  onChanged: onChanged,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (label == null && helperText == null) return control;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label case final String labelText) ...[
          AppLabel(
            text: labelText,
            requiredIndicator: requiredIndicator,
            tooltip: tooltip,
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        control,
        if (helperText case final String helper)
          AppFieldHelper(helper, maxLines: helperMaxLines),
      ],
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.value,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final T value;
  final String label;
  final bool selected;
  final bool enabled;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled && !selected ? () => onChanged!(value) : null,
          child: SizedBox(
            width: 44,
            height: 34,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  label,
                  style: AppTypography.of(context).labelMedium?.copyWith(
                    color: selected
                        ? colors.primaryForeground
                        : colors.mutedForeground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
