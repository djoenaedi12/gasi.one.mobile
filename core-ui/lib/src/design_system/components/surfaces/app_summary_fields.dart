import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';
import '../../foundations/app_spacing.dart';
import '../typography/app_text.dart';

class AppSummaryFields extends StatelessWidget {
  const AppSummaryFields({required this.fields, super.key});

  final List<({String label, String value})> fields;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.appColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Column(
      children: [
        for (final (index, field) in fields.indexed) ...[
          if (index > 0) const Divider(height: 1),
          AppSummaryFieldRow(label: field.label, value: field.value),
        ],
      ],
    ),
  );
}

/// A label and value row for composing summaries and grouped details.
class AppSummaryFieldRow extends StatelessWidget {
  const AppSummaryFieldRow({
    super.key,
    required this.label,
    required this.value,
    this.padding = const EdgeInsets.all(AppSpacing.sm),
  });

  final String label;
  final String value;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Expanded(child: AppText(label, tone: AppTextTone.muted)),
        Expanded(
          child: AppText(
            value,
            textAlign: TextAlign.end,
            variant: AppTextVariant.label,
          ),
        ),
      ],
    ),
  );
}
