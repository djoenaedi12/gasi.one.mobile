import 'package:flutter/widgets.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import 'features/attendance/data/attendance_calendar_repository_impl.dart';
import 'features/attendance/domain/attendance_calendar.dart';
import 'features/attendance/data/team/team_attendance_repository_impl.dart';
import 'features/attendance/domain/team/team_attendance.dart';
import 'features/attendance/presentation/pages/attendance_page.dart';
import 'features/attendance_correction/data/repositories/attendance_correction_repository_impl.dart';
import 'features/attendance_correction/presentation/pages/attendance_correction_form_page.dart';
import 'features/attendance_correction/presentation/pages/attendance_correction_page.dart';
import 'features/flex_hour/data/repositories/flex_hour_repository_impl.dart';
import 'features/flex_hour/presentation/pages/flex_hour_page.dart';
import 'features/work_from_home/data/repositories/work_from_home_repository_impl.dart';
import 'features/work_from_home/presentation/pages/work_from_home_page.dart';
import 'localization/l10n/time_attendance_localizations.dart';
import 'shared/attendance/data/attendance_record_repository_impl.dart';
import 'shared/attendance/data/attendance_schedule_repository_impl.dart';
import 'shared/attendance/domain/attendance_schedule_repository.dart';
import 'time_attendance_routes.dart';

/// Integration surface for the independently routed Time & Attendance slices.
final class TimeAttendanceFeatureModule implements AppFeatureModule {
  TimeAttendanceFeatureModule({required RequestApi api, required this.context})
    : repository = WorkFromHomeRepositoryImpl(api),
      flexHourRepository = FlexHourRepositoryImpl(api),
      correctionRepository = AttendanceCorrectionRepositoryImpl(api),
      attendanceRecords = AttendanceRecordRepositoryImpl(api),
      attendanceSchedules = AttendanceScheduleRepositoryImpl(api),
      attendanceCalendar = AttendanceCalendarRepositoryImpl(api),
      attachments = ApiRequestAttachmentRepository(api),
      references = ApiRequestReferenceRepository(api) {
    teamAttendance = TeamAttendanceRepositoryImpl(
      api: api,
      references: references,
      records: attendanceRecords,
    );
  }

  final BusinessContextProvider context;
  final WorkFromHomeRepositoryImpl repository;
  final FlexHourRepositoryImpl flexHourRepository;
  final AttendanceCorrectionRepositoryImpl correctionRepository;
  final AttendanceRecordRepositoryImpl attendanceRecords;
  late final TeamAttendanceRepository teamAttendance;
  final AttendanceScheduleRepository attendanceSchedules;
  final AttendanceCalendarRepository attendanceCalendar;
  final AttachmentRepository attachments;
  final RequestReferenceRepository references;

  @override
  String get id => 'time_attendance';

  @override
  Map<String, WidgetBuilder> get routes => {
    TimeAttendanceRoutes.attendance: (_) => AttendancePage(
      repository: attendanceRecords,
      schedules: attendanceSchedules,
      calendarRepository: attendanceCalendar,
      teamRepository: teamAttendance,
      contextProvider: context,
    ),
    TimeAttendanceRoutes.workFromHome: (_) => WorkFromHomePage(
      repository: repository,
      attachments: attachments,
      references: references,
      contextProvider: context,
    ),
    TimeAttendanceRoutes.flexHour: (_) => FlexHourPage(
      repository: flexHourRepository,
      attachments: attachments,
      references: references,
      contextProvider: context,
    ),
    TimeAttendanceRoutes.correction: (_) => AttendanceCorrectionPage(
      repository: correctionRepository,
      attendanceRecords: attendanceRecords,
      attachments: attachments,
      references: references,
      contextProvider: context,
    ),
    TimeAttendanceRoutes.correctionForm: _correctionForm,
  };

  Widget _correctionForm(BuildContext buildContext) {
    final settings = ModalRoute.of(buildContext)?.settings;
    final arguments = settings?.arguments;
    final argumentDate = arguments is Map ? arguments['date'] : arguments;
    final routeDate = Uri.tryParse(settings?.name ?? '')
        ?.queryParameters['date'];
    final initialDate = switch (argumentDate) {
      DateTime date => date,
      String date => DateTime.tryParse(date),
      _ => DateTime.tryParse(routeDate ?? ''),
    };
    return AttendanceCorrectionFormPage(
      repository: correctionRepository,
      attendanceRecords: attendanceRecords,
      attachments: attachments,
      contextProvider: context,
      initialDate: initialDate,
    );
  }

  @override
  Set<String> get publicRoutes => const {};

  @override
  Iterable<PickerDefinitionBase> get pickers => const [];

  @override
  Iterable<NotificationDestinationResolver> get notificationResolvers =>
      const [];

  @override
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates => const [
    TimeAttendanceLocalizations.delegate,
  ];

  @override
  Iterable<Locale> get supportedLocales =>
      TimeAttendanceLocalizations.supportedLocales;
}
