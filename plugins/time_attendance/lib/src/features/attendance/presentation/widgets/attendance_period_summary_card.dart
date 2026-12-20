import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:intl/intl.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../domain/attendance_period_summary.dart';
import '../attendance_summary_period.dart';
import 'attendance_metric_row.dart';

class AttendancePeriodSummaryCard extends StatelessWidget {
  const AttendancePeriodSummaryCard({
    super.key,
    required this.period,
    required this.result,
    required this.onSelectPeriod,
    required this.onPrevious,
    required this.onNext,
  });

  final AttendanceSummaryPeriod period;
  final Result<AttendancePeriodSummary>? result;
  final VoidCallback onSelectPeriod;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final colors = context.appColors;
    final summary = switch (result) {
      Success(:final data) => data,
      _ => null,
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: onSelectPeriod,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppSpacing.xxs,
                        children: [
                          Flexible(
                            child: AppText(
                              _periodLabel(strings.localeName),
                              variant: AppTextVariant.title,
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: colors.mutedForeground,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (period.canNavigate) ...[
                AppIconButton.ghost(
                  icon: Icons.chevron_left,
                  tooltip: period.kind == AttendancePeriodKind.year
                      ? strings.attendancePreviousYear
                      : strings.attendancePreviousMonth,
                  size: 32,
                  iconSize: 20,
                  onPressed: onPrevious,
                ),
                const SizedBox(width: AppSpacing.xs),
                AppIconButton.ghost(
                  icon: Icons.chevron_right,
                  tooltip: period.kind == AttendancePeriodKind.year
                      ? strings.attendanceNextYear
                      : strings.attendanceNextMonth,
                  size: 32,
                  iconSize: 20,
                  onPressed: onNext,
                ),
              ],
            ],
          ),
          AppSkeleton(
            enabled: result == null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                AppText(
                  strings.attendanceWorkingDays(
                    summary?.elapsedWorkingDays.toString() ?? '—',
                    summary?.totalWorkingDays.toString() ?? '—',
                  ),
                  variant: AppTextVariant.bodySmall,
                  tone: AppTextTone.muted,
                ),
                Divider(height: AppSpacing.md, color: colors.border),
                AttendanceMetricRow(
                  present: summary?.present,
                  noRecord: summary?.noRecord,
                  lateOrEarlyOut: summary?.lateOrEarlyOut,
                  incomplete: summary?.incomplete,
                ),
              ],
            ),
          ),
          if (result case FailureResult(:final failure))
            AppText(
              failure.localizedMessage(AppLocalizations.of(context)),
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.error,
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }

  String _periodLabel(String locale) {
    final range = period.range;
    return switch (period.kind) {
      AttendancePeriodKind.month => DateFormat.yMMMM(
        locale,
      ).format(range.start),
      AttendancePeriodKind.year => DateFormat.y(locale).format(range.start),
      AttendancePeriodKind.custom => _rangeLabel(locale),
    };
  }

  String _rangeLabel(String locale) {
    final range = period.range;
    final fullDate = DateFormat('d MMM y', locale);
    if (range.start == range.end) return fullDate.format(range.start);
    final startFormat = range.start.year == range.end.year
        ? DateFormat('d MMM', locale)
        : fullDate;
    return '${startFormat.format(range.start)} – ${fullDate.format(range.end)}';
  }
}
