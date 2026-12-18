import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../localization/l10n/time_attendance_localizations.dart';
import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';
import 'attendance_detail_cubit.dart';

String _actionLabel(
  TimeAttendanceLocalizations strings,
  WorkflowAction action,
) => switch (action) {
  WorkflowAction.approve => strings.approve,
  WorkflowAction.reject => strings.reject,
  WorkflowAction.sendBack => strings.sendBack,
  WorkflowAction.pullBack => strings.pullBack,
  WorkflowAction.revoke => strings.revoke,
  WorkflowAction.draft ||
  WorkflowAction.submit => throw ArgumentError.value(action),
};

AppButton buildAttendanceActionButton(
  BuildContext context,
  WorkflowAction action,
  VoidCallback? onPressed, {
  bool compact = false,
}) {
  final label = _actionLabel(TimeAttendanceLocalizations.of(context), action);
  return switch (action) {
    WorkflowAction.approve => AppButton.successOutline(
      label: label,
      onPressed: onPressed,
      compact: compact,
    ),
    WorkflowAction.reject ||
    WorkflowAction.revoke => AppButton.destructiveOutline(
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

Future<bool> runAttendanceAction<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft
>(
  BuildContext context,
  AttendanceDetailCubit<T, D> cubit,
  WorkflowAction action,
) async {
  final strings = TimeAttendanceLocalizations.of(context);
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
    successMessage: strings.actionSucceeded,
    failureMessage:
        result is FailureResult<void> &&
            result.failure.code == AttendanceDetailCubit.noSendBackTarget
        ? strings.noSendBackTarget
        : null,
  );
}

Future<String?> _confirmWorkflowAction(
  BuildContext context,
  TimeAttendanceLocalizations strings,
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
