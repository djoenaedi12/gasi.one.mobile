import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:intl/intl.dart';

import '../../design_system/components/app_bar/app_top_bar.dart';
import '../../design_system/components/surfaces/app_badge.dart';
import '../../design_system/components/surfaces/app_form_section.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_semantic_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../localization/request_localizations.dart';

AppBar buildRequestAppBar(
  BuildContext context, {
  required String title,
  Widget? leading,
  List<Widget>? actions,
  bool showDivider = false,
}) => AppTopBar(
  title: title,
  leading: leading,
  actions: actions ?? const [],
  showDivider: showDivider,
).toAppBar(context);

class RequestStatusBadge extends StatelessWidget {
  const RequestStatusBadge({super.key, required this.status, this.label});
  final WorkflowStatus status;
  final String? label;
  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final semanticColors = context.semanticColors;
    final (background, foreground) = switch (status) {
      WorkflowStatus.approved => (
        semanticColors.successContainer,
        semanticColors.onSuccessContainer,
      ),
      WorkflowStatus.rejected ||
      WorkflowStatus.cancelled ||
      WorkflowStatus.revoked => (
        colors.destructiveSoft,
        colors.destructiveText,
      ),
      WorkflowStatus.drafted => (colors.muted, colors.mutedForeground),
      WorkflowStatus.pulledBack => (
        semanticColors.infoContainer,
        colors.mutedForeground,
      ),
      _ => (semanticColors.warningContainer, semanticColors.onWarningContainer),
    };
    return AppBadge(
      label: label ?? RequestLocalizations.of(context).status(status.wireValue),
      backgroundColor: background,
      foregroundColor: foreground,
    );
  }
}

class RequestEmployeeHeader extends StatelessWidget {
  const RequestEmployeeHeader({
    super.key,
    required this.employee,
    this.trailing,
  });
  final EmployeeIdentity employee;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.person_outline),
    title: Text(employee.name),
    subtitle: employee.number == null ? null : Text(employee.number!),
    trailing: trailing,
  );
}

class RequestMetadataView extends StatelessWidget {
  const RequestMetadataView({super.key, required this.metadata});
  final RequestMetadata metadata;
  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(metadata.number),
    subtitle: metadata.createdAt == null
        ? null
        : Text(
            MaterialLocalizations.of(context)
                .formatMediumDate(metadata.createdAt!),
          ),
    trailing: RequestStatusBadge(status: metadata.status),
  );
}

class RequestApprovalHistory extends StatelessWidget {
  const RequestApprovalHistory({super.key, required this.history});
  final List<WorkflowHistoryEntry> history;

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    final entries = workflowActualHistory(history);
    final dateFormat = DateFormat(
      'd MMM y HH:mm',
      strings.locale.toLanguageTag(),
    );
    return AppFormSection(
      title: strings.approvalHistory,
      collapsible: true,
      children: [
        if (entries.isEmpty)
          AppText(strings.noApprovalHistory, tone: AppTextTone.muted),
        for (final entry in entries)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xxs,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  Expanded(
                    child: AppText(
                      entry.executor?.name ?? entry.nodeName ?? '—',
                      variant: AppTextVariant.label,
                    ),
                  ),
                  RequestStatusBadge(status: entry.status!),
                ],
              ),
              AppText(
                dateFormat.format(entry.executedAt!.toLocal()),
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
              if (entry.remark case final remark? when remark.trim().isNotEmpty)
                AppText(remark, tone: AppTextTone.muted),
            ],
          ),
      ],
    );
  }
}
