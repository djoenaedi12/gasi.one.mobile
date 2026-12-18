import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/dialogs/app_dialog.dart';
import '../../design_system/components/surfaces/app_card.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_radius.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../localization/request_localizations.dart';
import 'request_components.dart';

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

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    final applicant = this.applicant;
    return PopScope(
      canPop: !busy,
      child: AppDialog(
        header: AppDialogHeader(
          title: applicant?.name ?? title,
          subtitle: applicant?.number,
          leading: applicant == null
              ? null
              : RequestEmployeeAvatar(name: applicant.name, size: 32),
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
              if (approvalFlow case final flow?)
                RequestSummarySection(title: strings.approvalFlow, child: flow),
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

class RequestSummarySection extends StatelessWidget {
  const RequestSummarySection({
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

class RequestSummaryFields extends StatelessWidget {
  const RequestSummaryFields({required this.fields, super.key});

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
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: AppText(field.label, tone: AppTextTone.muted)),
                Expanded(
                  child: AppText(
                    field.value,
                    textAlign: TextAlign.end,
                    variant: AppTextVariant.label,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
