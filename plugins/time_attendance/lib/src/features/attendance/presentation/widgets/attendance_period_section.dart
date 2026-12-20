import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/attendance_overview_cubit.dart';
import 'attendance_period_dialog.dart';
import 'attendance_period_summary_card.dart';

class AttendancePeriodSection extends StatelessWidget {
  const AttendancePeriodSection({super.key, required this.state});

  final AttendanceOverviewState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AttendanceOverviewCubit>();
    return AttendancePeriodSummaryCard(
      period: state.period,
      result: state.summaryResult,
      onSelectPeriod: () => _selectPeriod(context, cubit),
      onPrevious: state.canChoosePreviousPeriod
          ? () => cubit.changePeriod(-1)
          : null,
      onNext: state.canChooseNextPeriod ? () => cubit.changePeriod(1) : null,
    );
  }

  Future<void> _selectPeriod(
    BuildContext context,
    AttendanceOverviewCubit cubit,
  ) async {
    final period = await AttendancePeriodDialog.show(
      context,
      period: state.period,
      today: state.today,
    );
    if (period != null && context.mounted) await cubit.selectPeriod(period);
  }
}
