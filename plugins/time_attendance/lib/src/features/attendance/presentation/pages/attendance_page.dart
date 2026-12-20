import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/domain/attendance_record_repository.dart';
import '../../../../shared/attendance/domain/attendance_schedule_repository.dart';
import '../../domain/attendance_calendar.dart';
import '../../domain/team/team_attendance.dart';
import '../cubits/team_attendance_cubit.dart';
import '../widgets/team/attendance_my_team_tab.dart';
import 'attendance_log_page.dart';
import '../cubits/attendance_overview_cubit.dart';
import '../widgets/attendance_me_tab.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({
    super.key,
    required this.repository,
    required this.schedules,
    required this.calendarRepository,
    required this.teamRepository,
    required this.contextProvider,
  });

  final AttendanceRecordRepository repository;
  final AttendanceScheduleRepository schedules;
  final AttendanceCalendarRepository calendarRepository;
  final TeamAttendanceRepository teamRepository;
  final BusinessContextProvider contextProvider;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => _overview()),
        BlocProvider(
          create: (_) {
            final cubit = TeamAttendanceCubit(teamRepository, contextProvider);
            unawaited(cubit.load());
            return cubit;
          },
        ),
      ],
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppTopBar(title: strings.attendance, showDivider: false),
          body: Column(
            children: [
              AppPageTabs(
                tabs: [
                  AppPageTab(label: strings.me),
                  AppPageTab(label: strings.myTeam),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    const AttendanceMeTab(),
                    AttendanceMyTeamTab(
                      onMemberTap: (employee) => _openMember(context, employee),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AttendanceOverviewCubit _overview({int? employeeId}) {
    final cubit = AttendanceOverviewCubit(
      repository: repository,
      schedules: schedules,
      calendarRepository: calendarRepository,
      contextProvider: contextProvider,
      subjectEmployeeId: employeeId,
    );
    unawaited(cubit.load());
    return cubit;
  }

  void _openMember(BuildContext context, EmployeeIdentity employee) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => _overview(employeeId: employee.id),
          child: AttendanceLogPage(
            title: employee.name,
            allowCorrection: false,
          ),
        ),
      ),
    );
  }
}
