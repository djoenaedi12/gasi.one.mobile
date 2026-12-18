import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../localization/l10n/time_attendance_localizations.dart';
import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';
import 'attendance_detail_cubit.dart';
import 'attendance_request_actions.dart';
import 'attendance_approval_timeline.dart';

class AttendanceRequestPreviewDialog<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft
>
    extends StatelessWidget {
  const AttendanceRequestPreviewDialog({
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
      BlocBuilder<AttendanceDetailCubit<T, D>, AttendanceDetailState<T>>(
        builder: _buildPreview,
      );

  Widget _buildPreview(BuildContext context, AttendanceDetailState<T> state) {
    final strings = TimeAttendanceLocalizations.of(context);
    final labels = RequestLocalizations.of(context);
    final cubit = context.read<AttendanceDetailCubit<T, D>>();
    if (state is! AttendanceDetailReady<T>) {
      final appStrings = AppLocalizations.of(context);
      return RequestSummaryDialog(
        title: title,
        sections: [
          if (state case AttendanceDetailFailed<T>(:final failure))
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
        RequestSummarySection(
          title: labels.request,
          child: RequestSummaryFields(
            fields: [
              if (request.assignee case final assignee? when request.assignment)
                (label: strings.assignee, value: assignee.name),
              ...summaryFields(context, request),
            ],
          ),
        ),
        if (request.description.isNotEmpty)
          RequestSummarySection(
            title: strings.reason,
            child: AppText(request.description, tone: AppTextTone.muted),
          ),
      ],
      approvalFlow: AttendanceApprovalTimeline<T, D>(request: request),
      actions: [
        if (canCancel)
          AppButton.destructiveOutline(
            label: labels.cancel,
            onPressed: state.processing ? null : () => _cancel(context, cubit),
          ),
        for (final action in cubit.actionsFor(request))
          buildAttendanceActionButton(
            context,
            action,
            state.processing
                ? null
                : () async {
                    if (await runAttendanceAction(context, cubit, action) &&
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
    AttendanceDetailCubit<T, D> cubit,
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
    AttendanceDetailCubit<T, D> cubit,
  ) async {
    final labels = RequestLocalizations.of(context);
    final strings = TimeAttendanceLocalizations.of(context);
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
