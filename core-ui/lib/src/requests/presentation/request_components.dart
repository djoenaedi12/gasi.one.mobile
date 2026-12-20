import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:intl/intl.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/feedback/app_loading.dart';
import '../../design_system/components/surfaces/app_badge.dart';
import '../../design_system/components/surfaces/app_form_section.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_semantic_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../localization/l10n/app_localizations.dart';
import '../localization/request_localizations.dart';
import 'request_action_dialog.dart';
import 'request_form_exit_dialog.dart';

AppBar buildRequestAppBar(
  BuildContext context, {
  required String title,
  Widget? leading,
  List<Widget>? actions,
  bool showDivider = false,
}) => AppBar(
  backgroundColor: context.appColors.card,
  foregroundColor: context.appColors.foreground,
  elevation: 0,
  shadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
  title: Text(title),
  leading: leading,
  actions: actions,
  bottom: showDivider
      ? PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: context.appColors.border,
          ),
        )
      : null,
);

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

class RequestDetailScaffold extends StatelessWidget {
  const RequestDetailScaffold({
    super.key,
    required this.title,
    required this.sections,
    this.metadata,
    this.employee,
    this.history,
    this.actions = const [],
  });
  final String title;
  final RequestMetadata? metadata;
  final EmployeeIdentity? employee;
  final List<Widget> sections;
  final List<WorkflowHistoryEntry>? history;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final children = [
      if (employee != null) RequestEmployeeHeader(employee: employee!),
      if (metadata != null) RequestMetadataView(metadata: metadata!),
      ...sections,
      if (history case final entries?) RequestApprovalHistory(history: entries),
    ];
    return Scaffold(
      appBar: buildRequestAppBar(context, title: title, showDivider: true),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.md,
        ),
        itemCount: children.length,
        itemBuilder: (_, index) => children[index],
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      ),
      bottomNavigationBar: actions.isEmpty ? null : _RequestActionBar(actions),
    );
  }
}

class RequestFormScaffold extends StatefulWidget {
  const RequestFormScaffold({
    super.key,
    required this.title,
    required this.sections,
    required this.onSave,
    this.actions = const [WorkflowAction.draft, WorkflowAction.submit],
    this.saveEnabled = true,
    this.submitEnabled = true,
    this.hasUnsavedChanges = false,
    this.submitSuccessMessage,
  });
  final String title;
  final List<Widget> sections;
  final List<WorkflowAction> actions;
  final bool saveEnabled;
  final bool submitEnabled;
  final bool hasUnsavedChanges;
  final String? submitSuccessMessage;
  final Future<Result<void>> Function(WorkflowAction) onSave;
  @override
  State<RequestFormScaffold> createState() => _RequestFormScaffoldState();
}

class _RequestFormScaffoldState extends State<RequestFormScaffold> {
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  bool _confirmingExit = false;

  bool _canSave(WorkflowAction action) =>
      !_busy &&
      widget.saveEnabled &&
      (action != WorkflowAction.submit || widget.submitEnabled);

  AppButton _actionButton(RequestLocalizations strings, WorkflowAction action) {
    final onPressed = _canSave(action) ? () => _save(action) : null;
    return action == WorkflowAction.draft
        ? AppButton.outline(label: strings.saveDraft, onPressed: onPressed)
        : AppButton.primary(label: strings.submit, onPressed: onPressed);
  }

  Future<void> _save(WorkflowAction action) async {
    if (!_canSave(action) || !_form.currentState!.validate()) {
      return;
    }
    _form.currentState!.save();
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final strings = RequestLocalizations.of(context);
    Result<void> result;
    try {
      result = await AppLoading.run(
        () => widget.onSave(action),
        status: AppLocalizations.of(context).loading,
      );
    } catch (_) {
      result = const FailureResult(UnknownFailure());
    }
    if (!mounted) return;
    final saved = await showRequestActionResult(
      context,
      result,
      successTitle: strings.actionSucceededTitle(action),
      successMessage: action == WorkflowAction.draft
          ? strings.draftSaved
          : widget.submitSuccessMessage ?? strings.requestSubmitted,
    );
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context, true);
    } else {
      setState(() => _busy = false);
    }
  }

  Future<void> _handlePop(bool didPop, Object? _) async {
    if (didPop || _busy || _confirmingExit || !widget.hasUnsavedChanges) return;

    _confirmingExit = true;
    try {
      final choice = await showRequestFormExitDialog(
        context,
        canSaveDraft: _canSave(WorkflowAction.draft),
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      switch (choice) {
        case RequestFormExitAction.discard:
          Navigator.of(context).pop();
        case RequestFormExitAction.saveDraft:
          await _save(WorkflowAction.draft);
        case null:
          return;
      }
    } finally {
      _confirmingExit = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    final buttons = [
      for (final action in widget.actions) _actionButton(strings, action),
    ];
    return PopScope(
      canPop: !_busy && !widget.hasUnsavedChanges,
      onPopInvokedWithResult: _handlePop,
      child: Scaffold(
        appBar: buildRequestAppBar(
          context,
          title: widget.title,
          showDivider: true,
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.md,
            ),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              IgnorePointer(
                ignoring: _busy,
                child: Column(children: widget.sections),
              ),
            ],
          ),
        ),
        bottomNavigationBar: buttons.isEmpty
            ? null
            : _RequestActionBar(buttons),
      ),
    );
  }
}

class _RequestActionBar extends StatelessWidget {
  const _RequestActionBar(this.actions);

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appColors.card,
    shape: Border(top: BorderSide(color: context.appColors.border)),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.md,
      ),
      child: actions.length <= 2
          ? Row(
              spacing: AppSpacing.sm,
              children: [for (final action in actions) Expanded(child: action)],
            )
          : Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: actions,
            ),
    ),
  );
}
