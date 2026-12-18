import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/feedback/app_loading.dart';
import '../../design_system/components/surfaces/app_initial_avatar.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_semantic_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/foundations/app_typography.dart';
import '../../localization/l10n/app_localizations.dart';
import '../localization/request_localizations.dart';
import 'request_action_dialog.dart';
import 'request_form_exit_dialog.dart';

AppBar buildRequestAppBar(
  BuildContext context, {
  required String title,
  Widget? leading,
  List<Widget>? actions,
}) => AppBar(
  backgroundColor: context.appColors.card,
  foregroundColor: context.appColors.foreground,
  elevation: 0,
  shadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
  title: Text(title),
  leading: leading,
  actions: actions,
);

Future<T?> showRequestModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(child: builder(context)),
  ),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        child: Text(
          label ?? RequestLocalizations.of(context).status(status.wireValue),
          style: AppTypography.of(context).labelMedium
              ?.copyWith(color: foreground),
        ),
      ),
    );
  }
}

class RequestEmployeeAvatar extends StatelessWidget {
  const RequestEmployeeAvatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) =>
      AppInitialAvatar(name: name, size: size);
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

class RequestApprovalProgress extends StatelessWidget {
  const RequestApprovalProgress({super.key, required this.history});
  final List<WorkflowHistoryEntry> history;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final entry in history)
        ListTile(
          leading: const Icon(Icons.check_circle_outline),
          title: Text(
            RequestLocalizations.of(context)
                .status(entry.status?.wireValue ?? 'PENDING'),
          ),
          subtitle: Text(
            [
              if (entry.executor != null) entry.executor!.name,
              if (entry.executedAt case final executedAt?)
                MaterialLocalizations.of(context)
                    .formatMediumDate(executedAt.toLocal()),
              if (entry.remark?.isNotEmpty == true) entry.remark!,
            ].join('\n'),
          ),
        ),
    ],
  );
}

class RequestDetailScaffold extends StatelessWidget {
  const RequestDetailScaffold({
    super.key,
    required this.title,
    required this.sections,
    this.metadata,
    this.employee,
    this.history = const [],
    this.actions = const [],
  });
  final String title;
  final RequestMetadata? metadata;
  final EmployeeIdentity? employee;
  final List<Widget> sections;
  final List<WorkflowHistoryEntry> history;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final children = [
      if (employee != null) RequestEmployeeHeader(employee: employee!),
      if (metadata != null) RequestMetadataView(metadata: metadata!),
      ...sections,
      if (history.isNotEmpty) RequestApprovalProgress(history: history),
    ];
    return Scaffold(
      appBar: buildRequestAppBar(context, title: title),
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
        appBar: buildRequestAppBar(context, title: widget.title),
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
