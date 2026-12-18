import 'package:flutter/material.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/patterns/app_empty_view.dart';
import '../localization/request_localizations.dart';

/// Empty state for a request list, including filtered results.
class RequestEmptyState extends StatelessWidget {
  const RequestEmptyState({this.filtered = false, this.onReset, super.key})
    : assert(
        !filtered || onReset != null,
        'onReset is required for a filtered empty state.',
      );

  final bool filtered;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    final colors = context.appColors;

    return AppEmptyView(
      icon: Icon(
        filtered ? Icons.search_off_rounded : Icons.inbox_outlined,
        size: 36,
        color: colors.primary,
      ),
      title: filtered ? strings.noMatchingFilters : strings.empty,
      description: filtered
          ? strings.noMatchingFiltersMessage
          : strings.emptyMessage,
      action: filtered
          ? AppButton.secondary(label: strings.reset, onPressed: onReset)
          : null,
    );
  }
}
