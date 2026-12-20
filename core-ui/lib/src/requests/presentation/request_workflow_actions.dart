import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/feedback/app_loading.dart';
import '../../localization/l10n/app_localizations.dart';
import '../application/request_detail_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_action_dialog.dart';

String _actionLabel(RequestLocalizations strings, WorkflowAction action) =>
    switch (action) {
      WorkflowAction.approve => strings.approve,
      WorkflowAction.reject => strings.reject,
      WorkflowAction.sendBack => strings.sendBack,
      WorkflowAction.pullBack => strings.pullBack,
      WorkflowAction.revoke => strings.revoke,
      WorkflowAction.revokeApproval => strings.confirmRevoke,
      WorkflowAction.draft ||
      WorkflowAction.submit => throw ArgumentError.value(action),
    };

AppButton buildRequestActionButton(
  BuildContext context,
  WorkflowAction action,
  VoidCallback? onPressed, {
  bool compact = false,
}) {
  final label = _actionLabel(RequestLocalizations.of(context), action);
  return switch (action) {
    WorkflowAction.approve => AppButton.successOutline(
      label: label,
      onPressed: onPressed,
      compact: compact,
    ),
    WorkflowAction.reject ||
    WorkflowAction.revoke ||
    WorkflowAction.revokeApproval => AppButton.destructiveOutline(
      label: label,
      onPressed: onPressed,
      compact: compact,
    ),
    _ => AppButton.outline(
      label: label,
      onPressed: onPressed,
      compact: compact,
    ),
  };
}

Future<bool>
runRequestAction<T extends WorkflowRequest, D extends WorkflowRequestDraft>(
  BuildContext context,
  RequestDetailCubit<T, D> cubit,
  WorkflowAction action,
) async {
  final strings = RequestLocalizations.of(context);
  final loadingLabel = AppLocalizations.of(context).loading;
  final result = action == WorkflowAction.approve
      ? await AppLoading.run(
          () => cubit.runAction(action, confirm: (_) async => ''),
          status: loadingLabel,
        )
      : await cubit.runAction(
          action,
          confirm: (remarkRequired) => context.mounted
              ? _confirmWorkflowAction(
                  context,
                  strings,
                  action,
                  remarkRequired: remarkRequired,
                )
              : Future.value(),
          runOperation: (operation) =>
              AppLoading.run(operation, status: loadingLabel),
        );
  if (!context.mounted) return false;
  return showRequestActionResult(
    context,
    result,
    successTitle: RequestLocalizations.of(context).actionSucceededTitle(action),
    successMessage: action == WorkflowAction.revoke
        ? strings.revocationRequestSent
        : strings.actionSucceeded,
    failureMessage:
        result is FailureResult<void> &&
            result.failure.code == RequestDetailCubit.noSendBackTarget
        ? strings.noSendBackTarget
        : null,
  );
}

Future<String?> _confirmWorkflowAction(
  BuildContext context,
  RequestLocalizations strings,
  WorkflowAction action, {
  required bool remarkRequired,
}) {
  final dialog = switch (action) {
    WorkflowAction.reject => (
      title: strings.rejectRequestTitle,
      message: strings.rejectRequestMessage,
      remarkHint: strings.rejectRequestHint,
      confirmLabel: strings.reject,
      tone: RequestActionDialogTone.destructive,
    ),
    WorkflowAction.sendBack => (
      title: strings.sendBackRequestTitle,
      message: strings.sendBackRequestMessage,
      remarkHint: strings.sendBackRequestHint,
      confirmLabel: strings.sendBack,
      tone: RequestActionDialogTone.neutral,
    ),
    WorkflowAction.pullBack => (
      title: strings.pullBackRequestTitle,
      message: strings.pullBackRequestMessage,
      remarkHint: remarkRequired
          ? RequestLocalizations.of(context).remark
          : null,
      confirmLabel: strings.pullBack,
      tone: RequestActionDialogTone.primary,
    ),
    WorkflowAction.revoke => (
      title: strings.requestRevocationTitle,
      message: strings.requestRevocationMessage,
      remarkHint: strings.revokeApprovalHint,
      confirmLabel: strings.sendRevocationRequest,
      tone: RequestActionDialogTone.destructive,
    ),
    WorkflowAction.revokeApproval => (
      title: strings.revokeApprovalTitle,
      message: strings.revokeApprovalMessage,
      remarkHint: strings.revokeApprovalHint,
      confirmLabel: strings.confirmRevoke,
      tone: RequestActionDialogTone.destructive,
    ),
    _ => throw ArgumentError.value(action),
  };
  return showRequestActionDialog(
    context,
    title: dialog.title,
    message: dialog.message,
    dismissLabel: action == WorkflowAction.pullBack
        ? strings.actionDialogKeepIt
        : strings.actionDialogBack,
    confirmLabel: dialog.confirmLabel,
    tone: dialog.tone,
    remarkHint: dialog.remarkHint,
    remarkRequired: remarkRequired,
  );
}
