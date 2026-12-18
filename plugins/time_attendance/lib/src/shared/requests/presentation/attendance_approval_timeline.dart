import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:intl/intl.dart';

import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';
import '../domain/attendance_approval_stages.dart';
import 'attendance_approval_timeline_cubit.dart';
import 'attendance_detail_cubit.dart';

class AttendanceApprovalTimeline<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft
>
    extends StatelessWidget {
  const AttendanceApprovalTimeline({required this.request, super.key});

  final T request;

  @override
  Widget build(BuildContext context) {
    final detail = context.read<AttendanceDetailCubit<T, D>>();
    return BlocProvider(
      key: ValueKey((request.metadata.id, request.metadata.workflowId)),
      create: (_) {
        final cubit = AttendanceApprovalTimelineCubit(detail.approvalFlow);
        unawaited(cubit.load());
        return cubit;
      },
      child:
          BlocBuilder<
            AttendanceApprovalTimelineCubit,
            Result<List<WorkflowApprovalNode>>?
          >(builder: _timeline),
    );
  }

  Widget _timeline(
    BuildContext context,
    Result<List<WorkflowApprovalNode>>? result,
  ) {
    final strings = RequestLocalizations.of(context);
    final route = switch (result) {
      Success<List<WorkflowApprovalNode>>(:final data) => data,
      _ => const <WorkflowApprovalNode>[],
    };
    final steps = attendanceApprovalStages(request, route);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        if (steps.isNotEmpty)
          RequestApprovalTimeline(
            steps: [for (final step in steps) _step(context, strings, step)],
          ),
        if (result == null)
          Semantics(
            label: AppLocalizations.of(context).loading,
            excludeSemantics: true,
            child: const AppSkeleton(
              child: ListTile(
                title: AppText('Approval stage'),
                subtitle: AppText('Loading approval flow'),
              ),
            ),
          )
        else if (result is FailureResult<List<WorkflowApprovalNode>>)
          Row(
            spacing: AppSpacing.xs,
            children: [
              Expanded(
                child: AppText(
                  strings.approvalFlowUnavailable,
                  tone: AppTextTone.muted,
                ),
              ),
              AppButton.link(
                label: strings.retry,
                onPressed: context.read<AttendanceApprovalTimelineCubit>().load,
              ),
            ],
          )
        else if (steps.isEmpty)
          AppText(strings.noApprovalStages, tone: AppTextTone.muted),
      ],
    );
  }

  RequestApprovalStep _step(
    BuildContext context,
    RequestLocalizations strings,
    AttendanceApprovalStage step,
  ) {
    final activity = step.activity;
    final nodeName = step.node?.name ?? '';
    if (activity != null) {
      final status = activity.status!;
      final time = DateFormat(
        'd MMM y HH:mm',
        strings.locale.toLanguageTag(),
      ).format(activity.executedAt!.toLocal());
      return RequestApprovalStep(
        title:
            activity.executor?.name ??
            (status == WorkflowStatus.submitted
                ? request.metadata.employee.name
                : activity.nodeName ?? nodeName),
        subtitle: '${strings.status(status.wireValue)} · $time',
        state: switch (status) {
          WorkflowStatus.rejected ||
          WorkflowStatus.cancelled ||
          WorkflowStatus.revoked => RequestApprovalStepState.stopped,
          WorkflowStatus.sentBack ||
          WorkflowStatus.pulledBack => RequestApprovalStepState.returned,
          WorkflowStatus.drafted => RequestApprovalStepState.pending,
          WorkflowStatus.approvalProcess => RequestApprovalStepState.waiting,
          WorkflowStatus.submitted ||
          WorkflowStatus.approved => RequestApprovalStepState.completed,
        },
        remark: activity.remark,
      );
    }

    final node = step.node!;
    final firstOwner = node.ownerName?.trim() ?? '';
    final ownerCount = node.ownerCount ?? 0;
    final workflowId = request.metadata.workflowId;
    final hasMoreOwners = firstOwner.isNotEmpty && ownerCount > 1;
    final detail = context.read<AttendanceDetailCubit<T, D>>();
    return RequestApprovalStep(
      title: firstOwner.isEmpty ? nodeName : firstOwner,
      subtitle: step.waiting ? strings.waiting : strings.upcoming,
      state: step.waiting
          ? RequestApprovalStepState.waiting
          : RequestApprovalStepState.pending,
      extraOwners: hasMoreOwners ? ownerCount - 1 : 0,
      onOwners: !hasMoreOwners || workflowId == null
          ? null
          : () => showRequestWorkflowOwnersDialog(
              context,
              nodeName: nodeName,
              load: (query) => detail.approvalOwners(
                workflowId: workflowId,
                nodeId: node.id,
                page: query.page,
                size: query.size,
              ),
            ),
    );
  }
}
