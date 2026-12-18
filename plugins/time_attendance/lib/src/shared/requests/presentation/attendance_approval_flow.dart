import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../domain/attendance_request.dart';

class AttendanceApprovalFlow extends StatelessWidget {
  const AttendanceApprovalFlow({
    super.key,
    required this.applicant,
    required this.executors,
    this.onPick,
  });

  final EmployeeIdentity? applicant;
  final List<AttendanceRequestExecutor> executors;
  final ValueChanged<AttendanceRequestExecutor>? onPick;

  @override
  Widget build(BuildContext context) {
    final steps = [
      if (applicant case final employee?)
        _ApprovalStep(label: employee.name, isApplicant: true),
      for (final executor in executors)
        _ApprovalStep(
          label: executor.employee?.name ?? executor.nodeName,
          onTap: executor.editable && onPick != null
              ? () => onPick!(executor)
              : null,
        ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Stack(
        children: [
          if (steps.length > 1)
            Positioned(
              top: 14,
              left: _ApprovalStep.width / 2,
              right: _ApprovalStep.width / 2,
              height: 1,
              child: ColoredBox(color: context.appColors.border),
            ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: steps),
        ],
      ),
    );
  }
}

class _ApprovalStep extends StatelessWidget {
  const _ApprovalStep({
    required this.label,
    this.isApplicant = false,
    this.onTap,
  });

  static const width = 104.0;
  final String label;
  final bool isApplicant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Column(
            spacing: AppSpacing.xxs,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isApplicant ? colors.primary : colors.card,
                  border: Border.all(
                    color: isApplicant ? colors.primary : colors.border,
                  ),
                ),
                child: isApplicant || onTap != null
                    ? Icon(
                        isApplicant
                            ? Icons.person_outline
                            : Icons.edit_outlined,
                        size: 14,
                        color: isApplicant
                            ? colors.primaryForeground
                            : colors.primary,
                      )
                    : null,
              ),
              AppText(
                label,
                variant: AppTextVariant.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
