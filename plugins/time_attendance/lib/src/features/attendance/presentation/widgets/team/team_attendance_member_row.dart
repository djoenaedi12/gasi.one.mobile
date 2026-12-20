import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../../shared/attendance/presentation/attendance_time_formatters.dart';
import '../../../domain/team/team_attendance.dart';
import '../attendance_log_status_badge.dart';

String teamFollowUpLabel(
  TeamFollowUpType type,
  TimeAttendanceLocalizations strings,
) => switch (type) {
  TeamFollowUpType.late => strings.attendanceLate,
  TeamFollowUpType.earlyOut => strings.attendanceEarlyOut,
  TeamFollowUpType.notCheckedIn => strings.attendanceNotCheckedIn,
  TeamFollowUpType.incomplete => strings.attendanceIncomplete,
};

class TeamAttendanceMemberRow extends StatelessWidget {
  const TeamAttendanceMemberRow({
    super.key,
    required this.member,
    required this.now,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(vertical: AppSpacing.sm),
  });

  final TeamAttendanceMember member;
  final DateTime now;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final colors = context.appColors;
    final record = member.record;
    final date = DateTime(now.year, now.month, now.day);
    final shift = formatAttendanceShiftInfo(record.shift, date, strings);
    final followUps = member.followUps(now);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            AppInitialAvatar(
              name: member.employee.name,
              variant: AppInitialAvatarVariant.accent,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xxs,
                children: [
                  AppText(member.employee.name, variant: AppTextVariant.label),
                  if (member.employee.number case final number?
                      when number.isNotEmpty)
                    AppText(
                      number,
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    ),
                  if (shift != null)
                    AppText(
                      shift,
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    ),
                  AppText(
                    strings.attendanceInOut(
                      formatAttendanceTime(record.checkIn, date, strings),
                      formatAttendanceTime(record.checkOut, date, strings),
                    ),
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 112),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: AppSpacing.xxs,
                children: [
                  if (member.scheduleUnavailable)
                    AppBadge(
                      label: strings.attendanceScheduleUnavailable,
                      backgroundColor: colors.muted,
                      foregroundColor: colors.mutedForeground,
                    )
                  else if (followUps.isEmpty)
                    AttendanceLogStatusBadge(
                      date: date,
                      today: date,
                      record: record,
                      holiday: member.entry.holiday,
                    )
                  else
                    for (final type in followUps)
                      AppBadge(
                        label: teamFollowUpLabel(type, strings),
                        backgroundColor: type == TeamFollowUpType.incomplete
                            ? colors.destructiveSoft
                            : colors.warningSoft,
                        foregroundColor: type == TeamFollowUpType.incomplete
                            ? colors.destructiveText
                            : colors.warningText,
                      ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                size: 18,
                color: colors.mutedForeground,
              ),
          ],
        ),
      ),
    );
  }
}
