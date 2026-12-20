import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/dialogs/app_dialog.dart';
import '../../design_system/components/feedback/app_skeleton.dart';
import '../../design_system/components/surfaces/app_card.dart';
import '../../design_system/components/surfaces/app_initial_avatar.dart';
import '../../design_system/components/surfaces/app_summary_section.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../localization/l10n/app_localizations.dart';
import '../localization/request_localizations.dart';

enum RequestSummaryResult { viewDetails, changed }

class RequestSummaryDialog extends StatelessWidget {
  const RequestSummaryDialog({
    required this.title,
    required this.sections,
    this.applicant,
    this.requestNumber,
    this.onViewDetails,
    this.approvalFlow,
    this.headerActions = const [],
    this.actions = const [],
    this.busy = false,
    this.loadingContent = false,
    super.key,
  });

  final String title;
  final EmployeeIdentity? applicant;
  final String? requestNumber;
  final List<Widget> sections;
  final VoidCallback? onViewDetails;
  final Widget? approvalFlow;
  final List<Widget> headerActions;
  final List<Widget> actions;
  final bool busy;
  final bool loadingContent;

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    final applicant = this.applicant;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (requestNumber case final number? when number.isNotEmpty)
          AppText(number, tone: AppTextTone.muted),
        ...sections,
        if (onViewDetails != null)
          AppCard(
            onTap: busy ? null : onViewDetails,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                Expanded(child: AppText(strings.viewDetails)),
                const Icon(Icons.chevron_right, size: 20),
              ],
            ),
          ),
      ],
    );
    return PopScope(
      canPop: !busy,
      child: AppDialog(
        header: AppDialogHeader(
          title: applicant?.name ?? title,
          subtitle: applicant?.number,
          leading: applicant == null
              ? null
              : AppInitialAvatar(name: applicant.name, size: 32),
          actions: headerActions,
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
          onClose: () {
            if (!busy) Navigator.pop(context);
          },
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              if (loadingContent)
                Semantics(
                  label: AppLocalizations.of(context).loading,
                  excludeSemantics: true,
                  child: AppSkeleton(child: content),
                )
              else
                content,
              if (approvalFlow case final flow?)
                AppSummarySection(title: strings.approvalFlow, child: flow),
            ],
          ),
        ),
        footer: actions.isEmpty
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppDialogDivider(),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: actions.length <= 3
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.sm,
                            children: [
                              for (final action in actions)
                                Expanded(child: action),
                            ],
                          )
                        : Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: actions,
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
