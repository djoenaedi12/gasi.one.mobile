import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:intl/intl.dart';

import '../../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../domain/team/team_attendance.dart';
import '../../../domain/attendance_calendar.dart';
import '../../cubits/team_attendance_cubit.dart';
import '../../pages/team_attendance_members_page.dart';
import '../attendance_metric_row.dart';
import 'team_attendance_member_row.dart';

class AttendanceMyTeamTab extends StatelessWidget {
  const AttendanceMyTeamTab({super.key, required this.onMemberTap});

  final ValueChanged<EmployeeIdentity> onMemberTap;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<TeamAttendanceCubit, Result<TeamAttendanceSnapshot>?>(
    builder: (context, state) {
      final cubit = context.read<TeamAttendanceCubit>();
      final strings = TimeAttendanceLocalizations.of(context);
      if (state case FailureResult(:final failure)) {
        return AppErrorView(
          message: failure.localizedMessage(AppLocalizations.of(context)),
          actionLabel: AppLocalizations.of(context).retry,
          onAction: cubit.load,
        );
      }
      final loading = state == null;
      final snapshot = switch (state) {
        Success(:final data) => data,
        _ => TeamAttendanceSnapshot(now: DateTime.now(), members: []),
      };
      final followUps = snapshot.followUpMembers;
      return RefreshIndicator(
        onRefresh: cubit.load,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AppSkeleton(
              enabled: loading,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            strings.attendanceToday,
                            variant: AppTextVariant.title,
                          ),
                        ),
                        AppText(
                          DateFormat(
                            'EEE, d MMM y',
                            strings.localeName,
                          ).format(snapshot.date),
                          variant: AppTextVariant.bodySmall,
                          tone: AppTextTone.muted,
                        ),
                      ],
                    ),
                    AppText(
                      strings.attendanceMembersCount(snapshot.members.length),
                      tone: AppTextTone.muted,
                      variant: AppTextVariant.bodySmall,
                    ),
                    Divider(height: 1, color: context.appColors.border),
                    AttendanceMetricRow(
                      present: loading ? null : snapshot.present,
                      noRecord: loading ? null : snapshot.noRecord,
                      lateOrEarlyOut: loading ? null : snapshot.lateOrEarlyOut,
                      incomplete: loading ? null : snapshot.incomplete,
                    ),
                    if (snapshot.unavailableSchedules > 0)
                      AppText(
                        '${strings.attendanceScheduleUnavailable} (${snapshot.unavailableSchedules})',
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                    Divider(height: 1, color: context.appColors.border),
                    _TeamLink(
                      label: strings.attendanceViewAllMembers,
                      onTap: loading
                          ? null
                          : () => _openMembers(context, false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSkeleton(
              enabled: loading,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            strings.attendanceNeedFollowUp,
                            variant: AppTextVariant.title,
                          ),
                        ),
                        _TeamLink(
                          label:
                              '${strings.attendanceViewAll} (${followUps.length})',
                          onTap: loading
                              ? null
                              : () => _openMembers(context, true),
                        ),
                      ],
                    ),
                    if (loading)
                      for (var index = 0; index < 3; index++)
                        TeamAttendanceMemberRow(
                          member: const TeamAttendanceMember(
                            employee: EmployeeIdentity(
                              id: 0,
                              name: 'Employee name',
                              number: '000000',
                            ),
                            entry: AttendanceLogEntry(),
                          ),
                          now: snapshot.now,
                        )
                    else if (followUps.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: AppText(
                          strings.attendanceNoFollowUp,
                          tone: AppTextTone.muted,
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      for (final (index, member)
                          in followUps.take(5).indexed) ...[
                        if (index > 0)
                          Divider(height: 1, color: context.appColors.border),
                        TeamAttendanceMemberRow(
                          member: member,
                          now: snapshot.now,
                          onTap: () => onMemberTap(member.employee),
                        ),
                      ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  void _openMembers(BuildContext context, bool followUpOnly) {
    final cubit = context.read<TeamAttendanceCubit>();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: TeamAttendanceMembersPage(
            followUpOnly: followUpOnly,
            onMemberTap: onMemberTap,
          ),
        ),
      ),
    );
  }
}

class _TeamLink extends StatelessWidget {
  const _TeamLink({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.sm),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xxs,
        children: [
          AppText(
            label,
            variant: AppTextVariant.label,
            tone: AppTextTone.primary,
          ),
          Icon(Icons.chevron_right, size: 18, color: context.appColors.primary),
        ],
      ),
    ),
  );
}
