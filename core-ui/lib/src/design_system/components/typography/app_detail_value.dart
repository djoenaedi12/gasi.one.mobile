import 'package:flutter/material.dart';

import '../../foundations/app_spacing.dart';
import 'app_text.dart';

/// A labeled value for read-only details.
class AppDetailValue extends StatelessWidget {
  const AppDetailValue(this.label, this.value, {super.key});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        AppText(
          label,
          variant: AppTextVariant.bodySmall,
          tone: AppTextTone.muted,
        ),
        AppText(value == null || value.trim().isEmpty ? '—' : value),
      ],
    );
  }
}
