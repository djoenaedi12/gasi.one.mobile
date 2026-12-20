import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:intl/intl.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../application/request_approval_timeline_cubit.dart';
import '../application/request_detail_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_approval_timeline.dart';
import 'request_page_skeleton.dart';
import 'request_workflow_owners_dialog.dart';

class RequestWorkflowTimeline<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft
>
    extends StatelessWidget {
  const RequestWorkflowTimeline({required this.request, super.key});

  final T request;

  @override
  Widget build(BuildContext context) {
    final detail = context.read<RequestDetailCubit<T, D>>();
    return BlocProvider(
      key: ValueKey((request.metadata.id, request.metadata.workflowId)),
      create: (_) {
        final cubit = RequestApprovalTimelineCubit(detail.approvalFlow);
        unawaited(cubit.load());
        return cubit;
      },
      child:
          BlocBuilder<
            RequestApprovalTimelineCubit,
            Result<List<WorkflowApprovalNode>>?
          >(builder: _timeline),
    );
  }

  Widget _timeline(
    BuildContext context,
    Result<List<WorkflowApprovalNode>>? result,
  ) {
    final strings = RequestLocalizations.of(context);
    if (result == null) {
      return const RequestPageSkeleton(
        sections: [RequestApprovalTimelineSkeleton()],
      );
    }
    final route = switch (result) {
      Success<List<WorkflowApprovalNode>>(:final data) => data,
      _ => const <WorkflowApprovalNode>[],
    };
    final steps = workflowApprovalStages(request, route);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        if (steps.isNotEmpty)
          RequestApprovalTimeline(
            steps: [for (final step in steps) _step(context, strings, step)],
          ),
        if (result is FailureResult<List<WorkflowApprovalNode>>)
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
                onPressed: context.read<RequestApprovalTimelineCubit>().load,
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
    WorkflowApprovalStage step,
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
    final detail = context.read<RequestDetailCubit<T, D>>();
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
