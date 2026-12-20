import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/app_bar/app_top_bar.dart';
import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/feedback/app_loading.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../localization/l10n/app_localizations.dart';
import '../localization/request_localizations.dart';
import 'request_action_bar.dart';
import 'request_action_dialog.dart';
import 'request_form_exit_dialog.dart';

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
        appBar: AppTopBar(title: widget.title),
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
            : RequestActionBar(actions: buttons),
      ),
    );
  }
}
