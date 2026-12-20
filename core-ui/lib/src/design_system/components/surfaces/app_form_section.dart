import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_spacing.dart';
import '../typography/app_text.dart';
import 'app_card.dart';

class AppFormSection extends StatefulWidget {
  const AppFormSection({
    super.key,
    required this.title,
    required this.children,
    this.collapsible = false,
  });

  final String title;
  final List<Widget> children;
  final bool collapsible;

  @override
  State<AppFormSection> createState() => _AppFormSectionState();
}

class _AppFormSectionState extends State<AppFormSection>
    with AutomaticKeepAliveClientMixin<AppFormSection> {
  bool _expanded = false;

  @override
  bool get wantKeepAlive => widget.collapsible;

  @override
  void didUpdateWidget(covariant AppFormSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collapsible != widget.collapsible) updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final title = AppText(widget.title, variant: AppTextVariant.title);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (widget.collapsible)
            Semantics(
              expanded: _expanded,
              button: true,
              child: InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Row(
                  spacing: AppSpacing.xs,
                  children: [
                    Expanded(child: title),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      color: context.appColors.mutedForeground,
                    ),
                  ],
                ),
              ),
            )
          else
            title,
          if (!widget.collapsible || _expanded) ...widget.children,
        ],
      ),
    );
  }
}
