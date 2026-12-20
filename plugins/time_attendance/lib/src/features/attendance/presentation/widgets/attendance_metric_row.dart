import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';

class AttendanceMetricRow extends StatelessWidget {
  const AttendanceMetricRow({
    super.key,
    required this.present,
    required this.noRecord,
    required this.lateOrEarlyOut,
    required this.incomplete,
  });

  final int? present;
  final int? noRecord;
  final int? lateOrEarlyOut;
  final int? incomplete;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final metrics = [
      (
        label: strings.attendancePresentNoRecord,
        value: '${present ?? '—'} / ${noRecord ?? '—'}',
      ),
      (
        label: strings.attendanceLateEarlyOut,
        value: lateOrEarlyOut?.toString() ?? '—',
      ),
      (
        label: strings.attendanceIncomplete,
        value: incomplete?.toString() ?? '—',
      ),
    ];
    final colors = context.appColors;
    return Table(
      border: TableBorder(verticalInside: BorderSide(color: colors.border)),
      children: [
        TableRow(
          children: [
            for (final metric in metrics)
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxs,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AppText(
                      metric.value,
                      variant: AppTextVariant.headingSmall,
                    ),
                  ),
                ),
              ),
          ],
        ),
        TableRow(
          children: [
            for (final metric in metrics)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: AppText(
                  metric.label,
                  variant: AppTextVariant.bodySmall,
                  tone: AppTextTone.muted,
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
