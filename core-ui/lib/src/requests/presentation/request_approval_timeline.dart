import 'package:flutter/material.dart';

import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_radius.dart';
import '../../design_system/foundations/app_semantic_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../localization/request_localizations.dart';

enum RequestApprovalStepState { completed, waiting, pending, returned, stopped }

class RequestApprovalStep {
  const RequestApprovalStep({
    required this.title,
    required this.subtitle,
    required this.state,
    this.remark,
    this.extraOwners = 0,
    this.onOwners,
  });

  final String title;
  final String subtitle;
  final RequestApprovalStepState state;
  final String? remark;
  final int extraOwners;
  final VoidCallback? onOwners;
}

class RequestApprovalTimeline extends StatelessWidget {
  const RequestApprovalTimeline({required this.steps, super.key});

  final List<RequestApprovalStep> steps;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, step) in steps.indexed)
        _ApprovalStep(step: step, connectNext: index < steps.length - 1),
    ],
  );
}

/// Timeline-shaped placeholder for use inside the shared loading skeleton.
class RequestApprovalTimelineSkeleton extends StatelessWidget {
  const RequestApprovalTimelineSkeleton({super.key, this.stepCount = 2});

  final int stepCount;

  @override
  Widget build(BuildContext context) => RequestApprovalTimeline(
    steps: [
      for (var index = 0; index < stepCount; index++)
        const RequestApprovalStep(
          title: 'Approver name',
          subtitle: 'Approval status',
          state: RequestApprovalStepState.pending,
        ),
    ],
  );
}

class _ApprovalStep extends StatelessWidget {
  const _ApprovalStep({required this.step, required this.connectNext});

  final RequestApprovalStep step;
  final bool connectNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final semantic = context.semanticColors;
    final (color, icon, iconColor) = switch (step.state) {
      RequestApprovalStepState.completed => (
        semantic.onSuccessContainer,
        Icons.check,
        colors.neutral,
      ),
      RequestApprovalStepState.waiting => (
        semantic.onSuccessContainer,
        null,
        null,
      ),
      RequestApprovalStepState.pending => (colors.input, null, null),
      RequestApprovalStepState.returned => (
        colors.subtleForeground,
        Icons.undo,
        colors.neutral,
      ),
      RequestApprovalStepState.stopped => (
        colors.destructiveText,
        Icons.close,
        colors.neutral,
      ),
    };
    return Stack(
      children: [
        if (connectNext)
          PositionedDirectional(
            start: 8,
            top: 18,
            bottom: 0,
            width: 1,
            child: ColoredBox(color: colors.border),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: connectNext ? AppSpacing.md : 0),
          child: Row(
            spacing: AppSpacing.sm,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: icon == null ? Colors.transparent : color,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 1.5),
                ),
                child: icon == null
                    ? null
                    : Icon(icon, size: 12, color: iconColor),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    Row(
                      spacing: AppSpacing.xs,
                      children: [
                        Flexible(
                          child: AppText(
                            step.title,
                            variant: AppTextVariant.label,
                          ),
                        ),
                        if (step.extraOwners > 0) _OwnersBadge(step: step),
                      ],
                    ),
                    AppText(
                      step.subtitle,
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    ),
                    if (step.remark case final remark? when remark.isNotEmpty)
                      AppText(
                        remark,
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OwnersBadge extends StatelessWidget {
  const _OwnersBadge({required this.step});

  final RequestApprovalStep step;

  @override
  Widget build(BuildContext context) {
    final label = RequestLocalizations.of(context).viewApprovers;
    final colors = context.appColors;
    final radius = BorderRadius.circular(AppRadius.lg);
    final badge = Material(
      color: colors.secondary,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: step.onOwners,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xxs,
            horizontal: AppSpacing.xs,
          ),
          child: AppText(
            '+${step.extraOwners}',
            variant: AppTextVariant.caption,
          ),
        ),
      ),
    );
    return step.onOwners == null
        ? badge
        : Tooltip(message: label, child: badge);
  }
}
