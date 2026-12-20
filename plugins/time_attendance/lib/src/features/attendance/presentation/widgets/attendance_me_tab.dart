import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../attendance_log_navigation.dart';
import '../cubits/attendance_overview_cubit.dart';
import '../pages/attendance_log_page.dart';
import 'attendance_log_feedback.dart';
import 'attendance_period_section.dart';
import 'attendance_recent_log_card.dart';
import 'attendance_daily_card.dart';

class AttendanceMeTab extends StatelessWidget {
  const AttendanceMeTab({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AttendanceOverviewCubit, AttendanceOverviewState>(
        builder: (context, state) {
          final cubit = context.read<AttendanceOverviewCubit>();
          final strings = TimeAttendanceLocalizations.of(context);
          final todayFailure = state.todayFailure;
          final recentFailure = state.recentFailure;
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (todayFailure != null)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppText(
                          strings.attendanceToday,
                          variant: AppTextVariant.title,
                        ),
                        AppErrorView(
                          message: todayFailure.localizedMessage(
                            AppLocalizations.of(context),
                          ),
                          actionLabel: AppLocalizations.of(context).retry,
                          onAction: cubit.load,
                        ),
                      ],
                    ),
                  )
                else
                  AppSkeleton(
                    enabled: state.todayLoading,
                    child: AttendanceDailyCard(
                      title: strings.attendanceToday,
                      date: state.today,
                      record: state.todayLoading
                          ? attendanceSkeletonRecord(state.today, strings)
                          : state.todayRecord,
                      scheduleLoading: state.scheduleLoading,
                      scheduleFailed: state.scheduleFailed,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                AttendancePeriodSection(state: state),
                const SizedBox(height: AppSpacing.sm),
                if (recentFailure != null)
                  AttendanceLogErrorCard(
                    title: strings.attendanceRecentLog,
                    failure: recentFailure,
                    onRetry: cubit.refreshPeriod,
                  )
                else if (state.recentLoading)
                  AttendanceLogSkeleton(
                    title: strings.attendanceRecentLog,
                    today: state.today,
                    dates: state.recentDates,
                    onViewAll: () => _viewAll(context, cubit),
                  )
                else
                  AttendanceRecentLogCard(
                    today: state.today,
                    dates: state.recentDates,
                    records: state.recentRecords,
                    onViewAll: () => _viewAll(context, cubit),
                    onRecordTap: (date, entry) =>
                        openAttendanceLog(context, date: date, entry: entry),
                  ),
              ],
            ),
          );
        },
      );

  void _viewAll(BuildContext context, AttendanceOverviewCubit cubit) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            BlocProvider.value(value: cubit, child: const AttendanceLogPage()),
      ),
    );
  }
}
