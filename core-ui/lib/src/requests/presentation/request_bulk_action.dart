import 'package:flutter/widgets.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/feedback/app_loading.dart';
import '../../design_system/patterns/app_result_content.dart';
import '../../localization/failure_localization.dart';
import '../../localization/l10n/app_localizations.dart';
import '../application/request_selection_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_action_dialog.dart';

/// Returns true when at least one request changed and the list needs a refresh.
Future<bool> runRequestBulkAction<T>(
  BuildContext context, {
  required WorkflowAction action,
  required RequestSelectionCubit<T> selection,
  required Future<Result<bool>> Function(Set<int>)? resolveRejectRemarkRequired,
  required bool Function() isWorkspaceCurrent,
}) async {
  final selected = selection.state;
  if (selected.busy || selected.selectedIds.isEmpty) return false;
  bool selectionIsCurrent() =>
      isWorkspaceCurrent() && identical(selection.state, selected);

  final strings = RequestLocalizations.of(context);
  final loadingLabel = AppLocalizations.of(context).loading;
  var remark = '';
  if (action == WorkflowAction.reject) {
    var remarkRequired = false;
    if (resolveRejectRemarkRequired != null) {
      final result = await AppLoading.run(
        () => resolveRejectRemarkRequired(selected.selectedIds),
        status: loadingLabel,
      );
      if (!context.mounted || !selectionIsCurrent()) return false;
      switch (result) {
        case Success<bool>(:final data):
          remarkRequired = data;
        case FailureResult<bool>(:final failure):
          if (failure is! CancelledFailure) {
            await showRequestResult(
              context,
              status: AppResultStatus.failure,
              message: failure.localizedMessage(AppLocalizations.of(context)),
            );
          }
          return false;
      }
    }

    if (!context.mounted) return false;
    final input = await showRequestActionDialog(
      context,
      title: strings.bulkRejectTitle(selected.selectedIds.length),
      message: strings.bulkRejectMessage,
      dismissLabel: strings.back,
      confirmLabel: strings.rejectAll,
      tone: RequestActionDialogTone.destructive,
      remarkHint: strings.rejectionReason,
      remarkRequired: remarkRequired,
    );
    if (input == null) return false;
    remark = input;
  }

  if (!selectionIsCurrent()) return false;
  final result = await AppLoading.run(
    () => selection.run(action, remark: remark),
    status: loadingLabel,
  );
  if (!context.mounted || !isWorkspaceCurrent()) return false;
  final succeeded = result.succeeded.length;
  final failed = result.failures.length;
  if (succeeded == 0 && failed == 0) return false;
  await showRequestResult(
    context,
    status: failed == 0 ? AppResultStatus.success : AppResultStatus.failure,
    message: strings.bulkResult(succeeded, failed),
    title: failed == 0
        ? strings.actionSucceededTitle(action)
        : succeeded > 0
        ? strings.bulkPartialFailure
        : null,
  );
  return succeeded > 0;
}
