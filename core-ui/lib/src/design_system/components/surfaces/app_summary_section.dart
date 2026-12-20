import 'package:flutter/material.dart';

import '../../foundations/app_spacing.dart';
import '../typography/app_text.dart';

class AppSummarySection extends StatelessWidget {
  const AppSummarySection({
    required this.title,
    required this.child,
    super.key,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      AppText(title, variant: AppTextVariant.label),
      child,
    ],
  );
}
