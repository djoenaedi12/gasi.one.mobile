import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';
import '../../foundations/app_spacing.dart';
import '../../foundations/app_typography.dart';

class AppPageTab {
  const AppPageTab({required this.label, this.count});

  final String label;
  final int? count;
}

/// Shared page navigation tabs with optional count badges.
class AppPageTabs extends StatelessWidget {
  const AppPageTabs({
    required this.tabs,
    this.controller,
    this.enabled = true,
    super.key,
  });

  final List<AppPageTab> tabs;
  final TabController? controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: IgnorePointer(
          ignoring: !enabled,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxs),
              child: TabBar(
                controller: controller,
                dividerHeight: 0,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: colors.border),
                ),
                labelColor: colors.foreground,
                unselectedLabelColor: colors.mutedForeground,
                labelStyle: AppTypography.of(context).labelLarge,
                tabs: [for (final tab in tabs) _buildTab(tab)],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Tab _buildTab(AppPageTab tab) => Tab(
    height: 42,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(tab.label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (tab.count case final count? when count > 0) ...[
          const SizedBox(width: AppSpacing.xs),
          _TabCountBadge(count: count),
        ],
      ],
    ),
  );
}

class _TabCountBadge extends StatelessWidget {
  const _TabCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.appColors.secondary,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.controlInset,
        vertical: AppSpacing.xxs,
      ),
      child: Text(
        '$count',
        style: AppTypography.of(context).labelSmall
            ?.copyWith(color: context.appColors.secondaryForeground),
      ),
    ),
  );
}
