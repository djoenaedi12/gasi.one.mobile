import 'package:flutter/material.dart';
import 'package:gasione_core_ui/src/design_system/components/typography/app_text.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_colors.dart';
import 'package:gasione_core_ui/src/design_system/foundations/app_spacing.dart';

class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    required this.title,
    this.description,
    this.icon,
    this.action,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primary.withValues(alpha: 0.10),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.05),
                    spreadRadius: 8,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child:
                  icon ??
                  Icon(Icons.inbox_outlined, size: 36, color: colors.primary),
            ),
            const SizedBox(height: AppSpacing.md),
            AppText(
              title,
              textAlign: TextAlign.center,
              variant: AppTextVariant.title,
            ),
            if (description != null && description!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              AppText(
                description!,
                textAlign: TextAlign.center,
                tone: AppTextTone.muted,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
