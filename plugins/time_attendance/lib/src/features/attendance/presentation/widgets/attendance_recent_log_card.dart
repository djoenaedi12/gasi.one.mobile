import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../domain/attendance_calendar.dart';
import 'attendance_log_row.dart';

class AttendanceRecentLogCard extends StatelessWidget {
  const AttendanceRecentLogCard({
    super.key,
    required this.today,
    required this.dates,
    required this.records,
    this.title,
    this.onViewAll,
    this.onRecordTap,
  });

  final DateTime today;
  final List<DateTime> dates;
  final Map<DateTime, AttendanceLogEntry> records;
  final String? title;
  final VoidCallback? onViewAll;
  final void Function(DateTime, AttendanceLogEntry)? onRecordTap;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  title ?? strings.attendanceRecentLog,
                  variant: AppTextVariant.title,
                ),
              ),
              if (onViewAll != null)
                InkWell(
                  onTap: onViewAll,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xxs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.xxs,
                      children: [
                        AppText(
                          strings.attendanceViewAll,
                          variant: AppTextVariant.label,
                          tone: AppTextTone.primary,
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: context.appColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          for (final (index, date) in dates.indexed) ...[
            if (index > 0) Divider(height: 1, color: context.appColors.border),
            AttendanceLogRow(
              date: date,
              today: today,
              entry: records[date] ?? const AttendanceLogEntry(),
              onTap: onRecordTap == null
                  ? null
                  : () => onRecordTap!(
                      date,
                      records[date] ?? const AttendanceLogEntry(),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
