import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/buttons/app_icon_button.dart';
import '../../design_system/components/feedback/app_loading.dart';
import '../../design_system/components/feedback/app_skeleton.dart';
import '../../design_system/components/feedback/app_snackbar.dart';
import '../../design_system/components/surfaces/app_summary_fields.dart';
import '../../design_system/components/surfaces/app_summary_section.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/patterns/app_error_view.dart';
import '../../localization/failure_localization.dart';
import '../../localization/l10n/app_localizations.dart';
import '../application/request_detail_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_action_dialog.dart';
import 'request_summary_dialog.dart';
import 'request_workflow_actions.dart';
import 'request_workflow_timeline.dart';

class RequestPreviewDialog<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft
>
    extends StatelessWidget {
  const RequestPreviewDialog({
    required this.title,
    required this.editTitle,
    required this.editFormBuilder,
    required this.summaryFields,
    required this.skeleton,
    super.key,
  });

  final String title;
  final String editTitle;
  final List<({String label, String value})> Function(BuildContext, T)
  summaryFields;
  final Widget skeleton;

  final Widget Function(T request) editFormBuilder;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RequestDetailCubit<T, D>, RequestDetailState<T>>(
        builder: _buildPreview,
      );

  Widget _buildPreview(BuildContext context, RequestDetailState<T> state) {
    final strings = RequestLocalizations.of(context);
    final labels = strings;
    final cubit = context.read<RequestDetailCubit<T, D>>();
    if (state is! RequestDetailReady<T>) {
      final appStrings = AppLocalizations.of(context);
      return RequestSummaryDialog(
        title: title,
        sections: [
          if (state case RequestDetailFailed<T>(:final failure))
            AppErrorView(
              message: failure.localizedMessage(appStrings),
              actionLabel: labels.retry,
              onAction: cubit.load,
            )
          else
            Semantics(
              label: appStrings.loading,
              excludeSemantics: true,
              child: AppSkeleton(child: skeleton),
            ),
        ],
      );
    }

    final request = state.request;
    final isApproval = cubit.mode == RequestMode.approval;
    final canCancel = cubit.canCancel(request);
    return RequestSummaryDialog(
      title: title,
      applicant: isApproval ? request.metadata.employee : null,
      requestNumber: isApproval ? null : request.metadata.number,
      busy: state.processing,
      loadingContent: state.preparingEdit,
      headerActions: [
        if (cubit.canEdit(request))
          AppIconButton.ghost(
            icon: Icons.edit_outlined,
            tooltip: editTitle,
            size: 32,
            iconSize: 18,
            onPressed: state.processing ? null : () => _edit(context, cubit),
          ),
      ],
      onViewDetails: () =>
          Navigator.pop(context, RequestSummaryResult.viewDetails),
      sections: [
        AppSummarySection(
          title: labels.request,
          child: AppSummaryFields(
            fields: [
              if (request.assignee case final assignee? when request.assignment)
                (label: strings.assignee, value: assignee.name),
              ...summaryFields(context, request),
            ],
          ),
        ),
        if (request.description.isNotEmpty)
          AppSummarySection(
            title: strings.reason,
            child: AppText(request.description, tone: AppTextTone.muted),
          ),
      ],
      approvalFlow: RequestWorkflowTimeline<T, D>(request: request),
      actions: [
        if (canCancel)
          AppButton.destructiveOutline(
            label: labels.cancel,
            onPressed: state.processing ? null : () => _cancel(context, cubit),
          ),
        for (final action in cubit.actionsFor(request))
          buildRequestActionButton(
            context,
            action,
            state.processing
                ? null
                : () async {
                    if (await runRequestAction(context, cubit, action) &&
                        context.mounted) {
                      Navigator.pop(context, RequestSummaryResult.changed);
                    }
                  },
            compact: isApproval,
          ),
      ],
    );
  }

  Future<void> _edit(
    BuildContext context,
    RequestDetailCubit<T, D> cubit,
  ) async {
    final result = await cubit.loadForPreviewEdit();
    if (!context.mounted) return;
    switch (result) {
      case FailureResult<T>(:final failure):
        AppSnackbar.failure(context, failure);
      case Success<T>(data: final request):
        if (!cubit.canEdit(request)) return;
        final changed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => editFormBuilder(request)),
        );
        if (!context.mounted || changed != true) return;
        Navigator.pop(context, RequestSummaryResult.changed);
    }
  }

  Future<void> _cancel(
    BuildContext context,
    RequestDetailCubit<T, D> cubit,
  ) async {
    final strings = RequestLocalizations.of(context);
    final labels = strings;
    final confirmation = await showRequestActionDialog(
      context,
      title: labels.cancelRequestTitle,
      message: strings.cancelRequestConfirmationMessage,
      dismissLabel: strings.actionDialogKeepIt,
      confirmLabel: labels.cancelRequest,
      tone: RequestActionDialogTone.destructive,
    );
    if (!context.mounted || confirmation == null) return;
    final appStrings = AppLocalizations.of(context);
    final result = await AppLoading.run(
      cubit.cancel,
      status: appStrings.loading,
    );
    if (!context.mounted) return;
    final cancelled = await showRequestActionResult(
      context,
      result,
      successTitle: labels.status(WorkflowStatus.cancelled.wireValue),
      successMessage: appStrings.requestCancelled,
    );
    if (context.mounted && cancelled) {
      Navigator.pop(context, RequestSummaryResult.changed);
    }
  }
}
