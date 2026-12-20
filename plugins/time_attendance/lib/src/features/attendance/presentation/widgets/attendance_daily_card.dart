import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:intl/intl.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/domain/attendance_record.dart';
import '../../../../shared/attendance/domain/attendance_shift.dart';
import '../../../../shared/attendance/presentation/attendance_time_formatters.dart';
import '../../domain/attendance_calendar.dart';
import 'attendance_log_status_badge.dart';

class AttendanceDailyCard extends StatelessWidget {
  const AttendanceDailyCard({
    super.key,
    required this.title,
    required this.date,
    required this.record,
    this.scheduleLoading = false,
    this.scheduleFailed = false,
    this.statusBadge,
    this.holiday,
    this.onTap,
  });

  final String title;
  final DateTime date;
  final AttendanceRecord record;
  final bool scheduleLoading;
  final bool scheduleFailed;
  final Widget? statusBadge;
  final AttendanceHoliday? holiday;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final colors = context.appColors;
    final shift = record.shift;
    final (status, statusColor) = switch (record.status) {
      AttendanceRecordStatus.notCheckedIn => (
        strings.attendanceNotCheckedIn,
        colors.mutedForeground,
      ),
      AttendanceRecordStatus.checkedIn => (
        strings.attendanceCheckedIn,
        colors.successText,
      ),
      AttendanceRecordStatus.checkedOut => (
        strings.attendanceCheckedOut,
        colors.successText,
      ),
    };
    final dateLabel = DateFormat(
      'EEEE, d MMMM y',
      strings.localeName,
    ).format(date);
    final holiday = this.holiday;
    final shiftName = switch (shift) {
      _ when holiday?.isObserved == true => attendanceHolidayLabel(
        holiday!,
        strings,
      ),
      AttendanceShift(name: final name?) => name,
      AttendanceShift(dayOff: true) => strings.attendanceDayOff,
      null when scheduleFailed => strings.attendanceScheduleUnavailable,
      null => strings.attendanceNoShift,
      _ => '—',
    };
    final shiftHours = holiday?.isObserved == true
        ? '—'
        : formatAttendanceShiftHours(shift, date, strings) ?? '—';
    final location = record.status == AttendanceRecordStatus.notCheckedIn
        ? shift?.workingLocation
        : record.workingLocation;
    final mapAddress = record.location;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              AppText(title, variant: AppTextVariant.title),
              Expanded(
                child: AppText(
                  dateLabel,
                  variant: AppTextVariant.bodySmall,
                  tone: AppTextTone.muted,
                  textAlign: TextAlign.end,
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
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: AppSkeleton(
                enabled: scheduleLoading,
                child: Row(
                  spacing: AppSpacing.xs,
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppText(
                        scheduleLoading ? strings.workSchedule : shiftName,
                        variant: AppTextVariant.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: AppText(
                        scheduleLoading ? '00:00 – 00:00' : shiftHours,
                        variant: AppTextVariant.bodySmall,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (holiday?.description case final description?)
            AppText(
              description,
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
            ),
          if (statusBadge case final badge?)
            Align(alignment: Alignment.centerLeft, child: badge)
          else
            Row(
              spacing: AppSpacing.xs,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 8),
                ),
                Expanded(child: AppText(status, variant: AppTextVariant.label)),
              ],
            ),
          Column(
            children: [
              _AttendanceTimeRow(
                label: strings.checkIn,
                time: record.checkIn,
                date: date,
                icon: Icons.login_outlined,
                background: colors.successSoft,
                foreground: colors.successText,
                isLate: statusBadge == null ? record.late : null,
              ),
              Divider(height: AppSpacing.md, color: colors.border),
              _AttendanceTimeRow(
                label: strings.checkOut,
                time: record.checkOut,
                date: date,
                icon: Icons.logout_outlined,
                background: colors.destructiveSoft,
                foreground: colors.destructiveText,
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 18,
                color: colors.mutedForeground,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      strings.workingLocation,
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    ),
                    AppText(location ?? '—'),
                    if (mapAddress != null)
                      AppText(
                        mapAddress,
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceTimeRow extends StatelessWidget {
  const _AttendanceTimeRow({
    required this.label,
    required this.time,
    required this.date,
    required this.icon,
    required this.background,
    required this.foreground,
    this.isLate,
  });

  final String label;
  final DateTime? time;
  final DateTime date;
  final IconData icon;
  final Color background;
  final Color foreground;

  /// True when check-in exceeds the permitted grace period.
  final bool? isLate;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final colors = context.appColors;
    return Row(
      spacing: AppSpacing.xs,
      children: [
        AppIconTile(
          icon: icon,
          size: 32,
          iconSize: 18,
          radius: AppRadius.sm,
          backgroundColor: background,
          foregroundColor: foreground,
        ),
        Expanded(flex: 3, child: AppText(label, tone: AppTextTone.muted)),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: AppSpacing.xxs,
            children: [
              AppText(
                formatAttendanceTime(time, date, strings),
                variant: AppTextVariant.title,
                textAlign: TextAlign.end,
              ),
              if (isLate == true)
                AppBadge(
                  label: strings.attendanceLate,
                  backgroundColor: colors.warningSoft,
                  foregroundColor: colors.warningText,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
