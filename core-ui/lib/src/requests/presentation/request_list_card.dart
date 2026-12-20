import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/surfaces/app_card.dart';
import '../../design_system/components/surfaces/app_initial_avatar.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/foundations/app_typography.dart';

/// Request-list card layout shared by loaded content and skeletons.
class RequestListCard extends StatelessWidget {
  const RequestListCard({
    super.key,
    required this.employee,
    required this.statusBadge,
    required this.primaryText,
    this.primaryTrailingText,
    required this.detail,
    this.detailIcon,
    required this.requestNumber,
    required this.submissionLabel,
  });

  final EmployeeIdentity employee;
  final Widget statusBadge;
  final String primaryText;
  final String? primaryTrailingText;
  final String detail;
  final IconData? detailIcon;
  final String requestNumber;
  final String? submissionLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final metadataStyle = typography.bodySmall?.copyWith(
      color: colors.mutedForeground,
    );
    final detailStyle = typography.bodyMedium?.copyWith(
      color: colors.mutedForeground,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: AppSpacing.xs,
              children: [
                AppInitialAvatar(name: employee.name, size: 36),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.name,
                        style: typography.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (employee.number case final number?
                          when number.isNotEmpty)
                        Text(
                          number,
                          style: metadataStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                statusBadge,
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Divider(height: 1, color: colors.border),
            const SizedBox(height: AppSpacing.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(primaryText, style: typography.titleMedium),
                ),
                if (primaryTrailingText case final value?) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Text(value, style: metadataStyle),
                ],
              ],
            ),
            if (detail.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxs),
              Row(
                children: [
                  if (detailIcon case final icon?) ...[
                    Icon(icon, size: 16, color: colors.primary),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Expanded(child: Text(detail, style: detailStyle)),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            if (submissionLabel != null && requestNumber.isNotEmpty) ...[
              Text(requestNumber, style: metadataStyle),
              const SizedBox(height: AppSpacing.xxs),
            ],
            Row(
              spacing: AppSpacing.xs,
              children: [
                Expanded(
                  child: Text(
                    submissionLabel ?? requestNumber,
                    style: metadataStyle,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: colors.mutedForeground,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
