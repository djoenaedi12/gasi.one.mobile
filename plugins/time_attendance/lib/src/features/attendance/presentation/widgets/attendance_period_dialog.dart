import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../attendance_summary_period.dart';

class AttendancePeriodDialog extends StatefulWidget {
  const AttendancePeriodDialog({
    super.key,
    required this.period,
    required this.today,
  });

  final AttendanceSummaryPeriod period;
  final DateTime today;

  static Future<AttendanceSummaryPeriod?> show(
    BuildContext context, {
    required AttendanceSummaryPeriod period,
    required DateTime today,
  }) => showDialog<AttendanceSummaryPeriod>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AttendancePeriodDialog(period: period, today: today),
  );

  @override
  State<AttendancePeriodDialog> createState() => _AttendancePeriodDialogState();
}

class _AttendancePeriodDialogState extends State<AttendancePeriodDialog> {
  final _form = GlobalKey<FormState>();

  Future<void> _select(AttendancePeriodKind kind) async {
    final AttendanceSummaryPeriod period;
    switch (kind) {
      case AttendancePeriodKind.month:
        period = AttendanceSummaryPeriod.month(widget.today);
      case AttendancePeriodKind.year:
        period = AttendanceSummaryPeriod.year(widget.today);
      case AttendancePeriodKind.custom:
        final range = widget.period.range;
        final selected = await showAppDateRangePicker(
          context,
          firstDate: AttendanceSummaryPeriod.firstDate,
          lastDate: widget.today,
          initialDateRange: DateTimeRange(
            start: range.start,
            end: range.end.isAfter(widget.today) ? widget.today : range.end,
          ),
        );
        if (!mounted) return;
        if (selected == null) {
          _form.currentState?.reset();
          return;
        }
        period = AttendanceSummaryPeriod.custom(selected);
    }
    if (mounted) Navigator.pop(context, period);
  }

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final period = widget.period;
    return AppDialog(
      header: AppDialogHeader(title: strings.attendanceSelectPeriod),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Form(
          key: _form,
          child: AppRadioGroup<AttendancePeriodKind>(
            label: strings.attendanceSelectPeriod,
            labelVisible: false,
            compact: true,
            value: !period.canNavigate || period.isCurrent(widget.today)
                ? period.kind
                : null,
            options: [
              AppChoiceOption(
                value: AttendancePeriodKind.month,
                label: strings.thisMonth,
              ),
              AppChoiceOption(
                value: AttendancePeriodKind.year,
                label: strings.thisYear,
              ),
              AppChoiceOption(
                value: AttendancePeriodKind.custom,
                label: strings.customRange,
              ),
            ],
            onChanged: (kind) {
              if (kind != null) _select(kind);
            },
            onReselected: _select,
          ),
        ),
      ),
    );
  }
}
