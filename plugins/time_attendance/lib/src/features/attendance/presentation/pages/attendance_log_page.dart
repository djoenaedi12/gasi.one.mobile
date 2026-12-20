import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../attendance_log_navigation.dart';
import '../cubits/attendance_overview_cubit.dart';
import '../widgets/attendance_calendar_log_card.dart';
import '../widgets/attendance_full_log_card.dart';
import '../widgets/attendance_log_feedback.dart';
import '../widgets/attendance_period_section.dart';

enum _AttendanceLogView { list, calendar }

class AttendanceLogPage extends StatefulWidget {
  const AttendanceLogPage({super.key, this.title, this.allowCorrection = true});

  final String? title;
  final bool allowCorrection;

  @override
  State<AttendanceLogPage> createState() => _AttendanceLogPageState();
}

class _AttendanceLogPageState extends State<AttendanceLogPage> {
  _AttendanceLogView _view = _AttendanceLogView.list;
  DateTime? _selectedDate;

  void _changeView(_AttendanceLogView view) {
    if (_view == view) return;
    setState(() => _view = view);
  }

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final cubit = context.read<AttendanceOverviewCubit>();
    return Scaffold(
      appBar: AppTopBar(
        title: widget.title ?? strings.attendance,
        showDivider: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Center(
              child: AppSegmentedControl<_AttendanceLogView>(
                value: _view,
                options: {
                  _AttendanceLogView.list: strings.attendanceListView,
                  _AttendanceLogView.calendar: strings.attendanceCalendarView,
                },
                icons: const {
                  _AttendanceLogView.list: Icons.view_list_outlined,
                  _AttendanceLogView.calendar: Icons.calendar_month_outlined,
                },
                onChanged: _changeView,
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<AttendanceOverviewCubit, AttendanceOverviewState>(
        builder: (context, state) => RefreshIndicator(
          onRefresh: cubit.refreshPeriod,
          child: CustomScrollView(
            key: ValueKey(_view),
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.md),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: AttendancePeriodSection(state: state),
                    ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.sm),
                    ),
                    switch (state.periodResult) {
                      Success() when _view == _AttendanceLogView.calendar =>
                        SliverToBoxAdapter(
                          child: _calendarCard(context, state),
                        ),
                      Success(:final data) => AttendanceFullLogCard(
                        today: state.today,
                        data: data,
                        onRecordTap: (date, entry) => openAttendanceLog(
                          context,
                          date: date,
                          entry: entry,
                          allowCorrection: widget.allowCorrection,
                        ),
                      ),
                      FailureResult(:final failure) => SliverToBoxAdapter(
                        child: AttendanceLogErrorCard(
                          title: strings.attendanceLog,
                          failure: failure,
                          onRetry: cubit.refreshPeriod,
                        ),
                      ),
                      null when _view == _AttendanceLogView.calendar =>
                        SliverToBoxAdapter(
                          child: _calendarCard(context, state),
                        ),
                      null => SliverToBoxAdapter(
                        child: AttendanceLogSkeleton(
                          title: strings.attendanceLog,
                          today: state.today,
                          dates: state.recentDates,
                        ),
                      ),
                    },
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _calendarCard(BuildContext context, AttendanceOverviewState state) =>
      AttendanceCalendarLogCard(
        today: state.today,
        period: state.period,
        data: state.periodData,
        selectedDate: _selectedDate,
        onDateSelected: (date) => setState(() => _selectedDate = date),
        onRecordTap: (date, entry) => openAttendanceLog(
          context,
          date: date,
          entry: entry,
          allowCorrection: widget.allowCorrection,
        ),
      );
}
