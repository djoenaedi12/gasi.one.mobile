import 'package:flutter/material.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/buttons/app_icon_button.dart';
import '../../design_system/components/feedback/app_skeleton.dart';
import '../../design_system/components/inputs/app_text_form_field.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/foundations/app_typography.dart';
import '../../localization/l10n/app_localizations.dart';
import '../localization/request_localizations.dart';
import 'request_filters.dart';
import 'request_workspace_widgets.dart';

class RequestWorkspaceToolbar extends StatelessWidget {
  const RequestWorkspaceToolbar({
    super.key,
    required this.search,
    required this.searchHint,
    required this.busy,
    required this.filters,
    required this.moreFilterActive,
    required this.hasFilters,
    required this.loadingResults,
    required this.resultCount,
    required this.selectedSortLabel,
    required this.onSearch,
    required this.onClearSearch,
    required this.onOpenMoreFilter,
    required this.onOpenSingleFilter,
    required this.onOpenFilter,
    required this.onClearFilter,
    required this.onReset,
    required this.onSort,
  });

  final TextEditingController search;
  final String searchHint;
  final bool busy;
  final List<RequestFilterDefinition> filters;
  final bool? moreFilterActive;
  final bool hasFilters;
  final bool loadingResults;
  final ({int loaded, int total})? resultCount;
  final String? selectedSortLabel;
  final ValueChanged<String> onSearch;
  final VoidCallback onClearSearch;
  final VoidCallback? onOpenMoreFilter;
  final VoidCallback? onOpenSingleFilter;
  final ValueChanged<RequestFilterDefinition> onOpenFilter;
  final ValueChanged<RequestFilterUpdate> onClearFilter;
  final VoidCallback onReset;
  final VoidCallback? onSort;

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _searchRow(strings),
          if (filters.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _filterRow(strings),
          ],
          if (loadingResults || resultCount != null) ...[
            const SizedBox(height: AppSpacing.xs),
            _resultsRow(context, strings),
          ],
        ],
      ),
    );
  }

  Widget _searchRow(RequestLocalizations strings) => Row(
    children: [
      Expanded(
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: search,
          builder: (context, value, _) => AppTextFormField(
            controller: search,
            label: searchHint,
            labelVisible: false,
            hint: searchHint,
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: value.text.isEmpty
                ? null
                : AppIconButton.ghost(
                    icon: Icons.close,
                    tooltip: AppLocalizations.of(context).clearSearch,
                    onPressed: busy ? null : onClearSearch,
                    size: 40,
                    iconSize: 18,
                  ),
            enabled: !busy,
            textInputAction: TextInputAction.search,
            onChanged: onSearch,
          ),
        ),
      ),
      if (moreFilterActive case final active?) ...[
        const SizedBox(width: AppSpacing.xs),
        RequestWorkspaceMoreFiltersButton(
          active: active,
          tooltip: strings.moreFilters,
          onPressed: busy ? null : onOpenMoreFilter,
        ),
      ] else if (onOpenSingleFilter != null && filters.isEmpty)
        IconButton(
          onPressed: busy ? null : onOpenSingleFilter,
          icon: const Icon(Icons.filter_list),
          tooltip: strings.filter,
        ),
      if (selectedSortLabel == null && onSort != null) ...[
        const SizedBox(width: AppSpacing.xs),
        IconButton.outlined(
          onPressed: busy ? null : onSort,
          icon: const Icon(Icons.swap_vert),
          tooltip: strings.sort,
        ),
      ],
    ],
  );

  Widget _filterRow(RequestLocalizations strings) => Row(
    children: [
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              for (final filter in filters)
                RequestFilterChip(
                  label: filter.label,
                  active: filter.active,
                  onPressed: busy ? null : () => onOpenFilter(filter),
                  onClear: busy || filter.clear == null
                      ? null
                      : () => onClearFilter(filter.clear!),
                ),
            ],
          ),
        ),
      ),
      if (hasFilters)
        AppButton.link(
          label: strings.reset,
          onPressed: busy ? null : onReset,
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.sm,
            0,
            AppSpacing.sm,
          ),
        ),
    ],
  );

  Widget _resultsRow(BuildContext context, RequestLocalizations strings) {
    final count = resultCount ?? (loaded: 0, total: 0);
    final row = Row(
      children: [
        Expanded(
          child: Text(
            strings.loadedRequests(count.loaded, count.total),
            style: AppTypography.of(context).bodySmall
                ?.copyWith(color: context.appColors.mutedForeground),
          ),
        ),
        if (selectedSortLabel case final label?)
          TextButton.icon(
            onPressed: busy || loadingResults ? null : onSort,
            style: TextButton.styleFrom(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
              alignment: AlignmentDirectional.centerEnd,
            ),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.keyboard_arrow_down),
            label: Text(label),
          ),
      ],
    );
    return loadingResults
        ? ExcludeSemantics(child: AppSkeleton(child: row))
        : row;
  }
}
