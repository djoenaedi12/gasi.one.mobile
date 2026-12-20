import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_time_attendance/gasione_plugin_time_attendance.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/attendance_summary_period.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/pages/attendance_log_page.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/widgets/attendance_full_log_card.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/widgets/attendance_calendar_log_card.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/widgets/attendance_log_row.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/domain/attendance_calendar.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/widgets/attendance_log_dialog.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/widgets/attendance_period_summary_card.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/widgets/attendance_recent_log_card.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/widgets/attendance_daily_card.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/domain/attendance_record.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/domain/attendance_shift.dart';
import 'package:intl/intl.dart';

import 'support/attendance_test_api.dart';

final class _Context implements BusinessContextProvider {
  @override
  ActiveBusinessContext? get activeContext => ActiveBusinessContext(
    company: const CompanyIdentity(
      code: 'ACME',
      baseUrl: 'https://tenant.test',
    ),
    employee: const EmployeeIdentity(id: 7, name: 'Employee'),
    username: 'employee',
    serverTimezone: '+07:00',
    isManager: false,
    permissions: const {},
    sessionId: 'one',
  );

  @override
  Stream<ActiveBusinessContext?> get contextChanges => const Stream.empty();
}

void main() {
  late AttendanceTestApi client;
  late TimeAttendanceFeatureModule module;
  late bool hasTransactions;
  late bool transactionHasShift;
  late bool hasApprovedFlex;
  late bool regularDayOff;
  late bool hasCheckOut;
  late bool hasAttachments;
  late bool hasApprovedCorrection;
  late bool hasHistoricalTransaction;
  late bool calendarFails;
  late bool hasTeam;

  setUp(() {
    hasTransactions = true;
    transactionHasShift = true;
    hasApprovedFlex = true;
    regularDayOff = false;
    hasCheckOut = false;
    hasAttachments = false;
    hasApprovedCorrection = false;
    hasHistoricalTransaction = false;
    calendarFails = false;
    hasTeam = false;
    final context = _Context();
    client = AttendanceTestApi(
      respond: (call) {
        final path = Uri.parse(call.path).path;
        if (call.method == 'GET_BYTES') {
          return base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAIAAAADCAIAAAA2iEnWAAAAEElEQVR4nGNw6VgFRAwoFABZuwjFvmlF0gAAAABJRU5ErkJggg==',
          );
        }
        if (path == '/api/v1/employee/subordinate') {
          return attendanceTestPage([
            if (hasTeam)
              for (var id = 10; id < 17; id++)
                {'id': id, 'name': 'Member $id', 'code': 'EMP$id'},
          ]);
        }
        if (path == '/api/v1/attendance' &&
            call.values['employee.id'] is List) {
          final date = call.values['attendanceDate'];
          return attendanceTestPage([
            for (var id = 10; id < 16; id++) ...[
              {
                'attendance_date': date,
                'attendance_record': '$date 09:00:00',
                'attendance_status': 'CHECK_IN',
                'employee': {'id': id},
                'shift': {
                  'name': 'Office hour',
                  'schedule_in': '08:00:00',
                  'schedule_out': '17:00:00',
                },
              },
              {
                'attendance_date': date,
                'attendance_record': id == 10
                    ? '$date 16:00:00'
                    : '$date 17:00:00',
                'attendance_status': 'CHECK_OUT',
                'employee': {'id': id},
              },
            ],
          ]);
        }
        if (path == '/api/v1/customfield') {
          return attendanceTestPage([]);
        }
        if (path == '/api/v1/workflow/node/getoverridenode') {
          return const [];
        }
        if (path == '/api/v1/employee/schedule/generateShiftSchedule') {
          if (calendarFails) throw const ApiException(ApiExceptionType.network);
          final from = DateTime.parse(call.values['dateFrom'] as String);
          final to = DateTime.parse(call.values['dateTo'] as String);
          return [
            for (
              var date = from;
              !date.isAfter(to);
              date = DateTime(date.year, date.month, date.day + 1)
            )
              {
                'date': date.toIso8601String().split('T').first,
                'shift': {
                  'name':
                      regularDayOff && DateUtils.isSameDay(date, DateTime.now())
                      ? 'Day off'
                      : 'Regular shift',
                  'day_off':
                      regularDayOff &&
                      DateUtils.isSameDay(date, DateTime.now()),
                  'schedule_in': '08:00:00',
                  'schedule_out': '17:00:00',
                },
              },
          ];
        }
        if (path == '/api/v1/employee/schedule/generateSchedule') {
          return const [];
        }
        if (path == '/api/v1/employee/schedule/generateShiftWithSchedule') {
          final dayOff = call.values['employee'] == 16;
          return [
            {
              'date': call.values['dateFrom'],
              'schedule': {'override_public_holiday': false},
              'shift': {
                'name': dayOff ? 'Day off' : 'Team shift',
                'day_off': dayOff,
                'schedule_in': '08:00:00',
                'schedule_out': '17:00:00',
              },
            },
          ];
        }
        if (hasTeam && path == '/api/v1/attendance/flex-hour') {
          return attendanceTestPage([]);
        }
        if (path == '/api/v1/public-holiday') {
          return attendanceTestPage([]);
        }
        if (path == '/api/v1/attendance/correction') {
          final date = call.values['attendanceDate.lte'];
          return attendanceTestPage([
            if (hasApprovedCorrection)
              {
                'attendance_date': date,
                'workflow_status': 'APPROVED',
                'correction_type': 'CHECK_OUT',
                'check_out': '$date 17:10:00',
              },
          ]);
        }
        if (path == '/api/v1/employee/schedule/getShift') {
          return {
            'name': regularDayOff ? 'Day off' : 'Regular shift',
            'day_off': regularDayOff,
            'schedule_in': '08:00:00',
            'schedule_out': '17:00:00',
          };
        }
        if (path ==
            '/api/v1/attendance/flex-hour/getbyemployeeworkflowstatusanddate') {
          final today = DateTime.now().toIso8601String().split('T').first;
          final from = call.values['effectiveDate'] as String;
          final to = call.values['expiryDate'] as String;
          return [
            if (hasApprovedFlex &&
                today.compareTo(from) >= 0 &&
                today.compareTo(to) <= 0)
              {
                'effective_date': today,
                'expiry_date': today,
                'shift': {
                  'name': 'Approved flex shift',
                  'schedule_in': '09:00:00',
                  'schedule_out': '18:00:00',
                },
              },
          ];
        }
        final date =
            call.values['attendanceDate.lte'] ?? call.values['attendanceDate'];
        final from = call.values['attendanceDate.gte'];
        return attendanceTestPage([
          if (hasHistoricalTransaction && from is String && from != date)
            {
              'attendance_date': from,
              'attendance_record': '$from 08:00:00',
              'attendance_status': 'CHECK_IN',
              'employee': {'id': 7},
              'attachment': 'historical.jpg',
            },
          if (hasTransactions)
            {
              'attendance_date': date,
              'attendance_record': '$date 07:55:00',
              'attendance_status': 'CHECK_IN',
              'employee': {'id': 7},
              'working_location': {'name': 'Plaza Aminta'},
              'location_str': 'Jalan TB Simatupang',
              if (hasAttachments) 'attachment': 'check-in.jpg',
              if (transactionHasShift)
                'shift': {
                  'name': 'Recorded shift',
                  'schedule_in': '08:00:00',
                  'schedule_out': '17:00:00',
                  'dispensation': false,
                },
            },
          if (hasCheckOut)
            {
              'attendance_date': date,
              'attendance_record': '$date 17:05:00',
              'attendance_status': 'CHECK_OUT',
              'employee': {'id': 7},
              'working_location': {'name': 'Client site'},
              'location_str': 'Jalan Sudirman',
              if (hasAttachments)
                'medias': [
                  {
                    'id': 88,
                    'name': 'check-out.png',
                    'content_type': 'image/png',
                    'size': 100,
                  },
                ],
            },
        ]);
      },
    );
    module = TimeAttendanceFeatureModule(
      api: RequestApi(client: client, context: context, headers: () => {}),
      context: context,
    );
  });

  tearDown(() => client.close());

  test('contributes the attendance and request routes', () {
    expect(module.id, 'time_attendance');
    expect(module.routes.keys, {
      TimeAttendanceRoutes.attendance,
      TimeAttendanceRoutes.workFromHome,
      TimeAttendanceRoutes.flexHour,
      TimeAttendanceRoutes.correction,
      TimeAttendanceRoutes.correctionForm,
    });
    expect(module.publicRoutes, isEmpty);
    expect(module.notificationResolvers, isEmpty);
    expect(module.localizationsDelegates, isNotEmpty);
  });

  Future<void> openAttendance(WidgetTester tester) async {
    await tester.pumpWidget(
      PickerScope(
        launcher: PickerRegistry([
          attachmentPicker(),
          ...referencePickers(module.references),
        ]),
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: [
            AppLocalizations.delegate,
            RequestLocalizations.delegate,
            ...TimeAttendanceLocalizations.localizationsDelegates,
          ],
          supportedLocales: TimeAttendanceLocalizations.supportedLocales,
          onGenerateRoute: (settings) {
            final builder =
                module.routes[Uri.tryParse(settings.name ?? '')?.path];
            return builder == null
                ? null
                : MaterialPageRoute<void>(settings: settings, builder: builder);
          },
          home: Builder(
            builder: module.routes[TimeAttendanceRoutes.attendance]!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<AttendanceApiCall> attendanceCalls() => client.calls
      .where((call) => call.path.endsWith('/api/v1/attendance'))
      .toList();

  List<AttendanceApiCall> todayScheduleCalls() => client.calls
      .where(
        (call) =>
            call.path.endsWith('/getShift') ||
            (call.path.endsWith('/getbyemployeeworkflowstatusanddate') &&
                call.values['effectiveDate'] == call.values['expiryDate']),
      )
      .toList();

  testWidgets('attendance opens on Me and allows switching to My Team', (
    tester,
  ) async {
    await openAttendance(tester);

    expect(find.text('Attendance'), findsOneWidget);
    expect(tester.widget<AppBar>(find.byType(AppBar)).bottom, isNull);
    expect(find.text('Me'), findsOneWidget);
    expect(find.text('My Team'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Checked in'), findsOneWidget);
    expect(find.text('Plaza Aminta'), findsOneWidget);
    expect(find.text('Jalan TB Simatupang'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Jalan TB Simatupang')).dy,
      greaterThan(tester.getTopLeft(find.text('Plaza Aminta')).dy),
    );
    expect(find.text('Approved flex shift'), findsOneWidget);
    expect(find.text('Recorded shift'), findsNothing);
    expect(todayScheduleCalls(), isEmpty);
    expect(
      tester.getTopLeft(find.text('Checked in')).dy,
      greaterThan(tester.getBottomLeft(find.text('Approved flex shift')).dy),
    );
    expect(
      find.textContaining(RegExp(r'^\d{2}:\d{2}.* – \d{2}:\d{2}')),
      findsOneWidget,
    );
    expect(find.textContaining('Scheduled'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(AttendanceDailyCard),
        matching: find.text('On time'),
      ),
      findsNothing,
    );
    final summary = find.byType(AttendancePeriodSummaryCard);
    expect(
      find.descendant(of: summary, matching: find.text('Incomplete')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: summary, matching: find.text('Late / Early Out')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: summary, matching: find.text('Present / No record')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: summary,
        matching: find.textContaining(RegExp(r'^\d+ of \d+ working days$')),
      ),
      findsOneWidget,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Recent log'), findsOneWidget);
    final viewAll = find.widgetWithText(AppButton, 'View All');
    expect(tester.getSize(viewAll).height, lessThanOrEqualTo(32));
    expect(
      DefaultTextStyle.of(tester.element(find.text('View All'))).style.color,
      AppColors.light.primary,
    );
    final chevron = find.descendant(
      of: viewAll,
      matching: find.byIcon(Icons.chevron_right),
    );
    expect(
      IconTheme.of(tester.element(chevron)).color,
      AppColors.light.primary,
    );
    expect(
      tester.getTopRight(find.widgetWithText(AppBadge, 'In progress')).dx,
      closeTo(
        tester.getTopRight(find.widgetWithText(AppBadge, 'No record').first).dx,
        0.01,
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(attendanceCalls(), hasLength(2));
    final now = DateTime.now();
    expect(
      attendanceCalls().any(
        (call) =>
            call.values['employee.id'] == 7 &&
            call.values['attendanceDate.gte'] ==
                DateTime(
                  now.year,
                  now.month,
                  now.day > 4 ? now.day - 4 : 1,
                ).toIso8601String().split('T').first,
      ),
      isTrue,
    );
    final initialCallCount = client.calls.length;
    final tabs = DefaultTabController.of(tester.element(find.byType(TabBar)));
    expect(tabs.index, 0);

    await tester.tap(find.text('My Team'));
    await tester.pumpAndSettle();
    expect(tabs.index, 1);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Need follow-up'), findsOneWidget);
    expect(find.text('No follow-up needed'), findsOneWidget);

    await tester.drag(find.byType(TabBarView), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(tabs.index, 0);
    expect(client.calls, hasLength(initialCallCount + 1));
    expect(client.calls.last.path, endsWith('/api/v1/employee/subordinate'));
  });

  testWidgets('team loads members in bulk and filters follow-up locally', (
    tester,
  ) async {
    hasTeam = true;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await openAttendance(tester);
    expect(
      client.calls.where((call) => call.path.endsWith('/employee/subordinate')),
      isEmpty,
    );

    await tester.tap(find.text('My Team'));
    await tester.pumpAndSettle();
    expect(find.text('7 members'), findsOneWidget);
    expect(find.text('Present / No record'), findsOneWidget);
    expect(find.text('Late / Early Out'), findsOneWidget);
    expect(find.text('Incomplete'), findsOneWidget);
    expect(find.text('6 / 0'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Member 10'), findsOneWidget);
    expect(find.text('Member 15'), findsNothing);
    expect(find.text('Member 16'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    final bulk = attendanceCalls().where(
      (call) => call.values['employee.id'] is List,
    );
    expect(bulk, hasLength(1));
    expect(bulk.single.values['employee.id'], [10, 11, 12, 13, 14, 15, 16]);
    final schedules = client.calls
        .where((call) => call.path.endsWith('/generateShiftWithSchedule'))
        .toList();
    expect(schedules.map((call) => call.values['employee']), [
      10,
      11,
      12,
      13,
      14,
      15,
      16,
    ]);
    expect(
      schedules.every(
        (call) => call.values['dateFrom'] == call.values['dateTo'],
      ),
      isTrue,
    );

    final initialCalls = client.calls.length;
    await tester.tap(find.text('View All (6)'));
    await tester.pumpAndSettle();
    expect(find.text('Member 15'), findsOneWidget);
    expect(find.text('Member 10'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppFilterChip, 'Early Out'));
    await tester.pumpAndSettle();
    expect(find.text('Member 10'), findsOneWidget);
    expect(find.text('Member 11'), findsNothing);
    await tester.tap(find.widgetWithText(AppFilterChip, 'All'));
    await tester.enterText(find.byType(TextFormField), 'Member 13');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppText, 'Member 13'), findsOneWidget);
    expect(find.text('Member 10'), findsNothing);
    expect(client.calls, hasLength(initialCalls));

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('View all members'));
    await tester.pumpAndSettle();
    final firstMemberCard = find.widgetWithText(AppCard, 'Member 10');
    final secondMemberCard = find.widgetWithText(AppCard, 'Member 11');
    expect(firstMemberCard, findsOneWidget);
    expect(secondMemberCard, findsOneWidget);
    expect(
      tester.widget(firstMemberCard),
      isNot(same(tester.widget(secondMemberCard))),
    );
    await tester.enterText(find.byType(TextFormField), 'Member 16');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppText, 'Member 16'), findsOneWidget);
    expect(find.widgetWithText(AppBadge, 'Day off'), findsOneWidget);
    expect(client.calls, hasLength(initialCalls));

    await tester.tap(find.widgetWithText(AppText, 'Member 16'));
    await tester.pumpAndSettle();
    expect(find.byType(AttendanceLogPage), findsOneWidget);
    expect(
      attendanceCalls().where((call) => call.values['employee.id'] == 16),
      isNotEmpty,
    );
    await tester.ensureVisible(find.byType(AttendanceLogRow).first);
    await tester.tap(find.byType(AttendanceLogRow).first);
    await tester.pumpAndSettle();
    expect(find.byType(AttendanceLogDialog), findsOneWidget);
    expect(find.text('Request correction'), findsNothing);
  });

  testWidgets('attendance summary filters recent log without reloading Today', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await openAttendance(tester);
    final now = DateTime.now();
    final monthFormat = DateFormat.yMMMM('en');
    final today = DateTime(now.year, now.month, now.day);
    final todayRecord = tester
        .widget<AttendanceDailyCard>(find.byType(AttendanceDailyCard))
        .record;

    void expectRecentDates(DateTime from, DateTime to) {
      final recent = tester.widget<AttendanceRecentLogCard>(
        find.byType(AttendanceRecentLogCard),
      );
      expect(recent.today, today);
      expect(recent.dates.first, to);
      expect(recent.dates.last, from);
      expect(recent.dates.length, lessThanOrEqualTo(5));
      expect(
        attendanceCalls().any(
          (call) =>
              call.values['attendanceDate.gte'] ==
                  from.toIso8601String().split('T').first &&
              call.values['attendanceDate.lte'] ==
                  to.toIso8601String().split('T').first,
        ),
        isTrue,
      );
      expect(
        tester
            .widget<AttendanceDailyCard>(find.byType(AttendanceDailyCard))
            .record,
        same(todayRecord),
      );
    }

    Finder arrow(String tooltip) => find.byWidgetPredicate(
      (widget) => widget is AppIconButton && widget.tooltip == tooltip,
    );

    void expectDisabledGhost(String tooltip) {
      final button = arrow(tooltip);
      expect(tester.widget<AppIconButton>(button).onPressed, isNull);
      final material = tester.widget<Material>(
        find.descendant(of: button, matching: find.byType(Material)).first,
      );
      expect(material.color, Colors.transparent);
      expect(
        (material.shape! as RoundedRectangleBorder).side.color,
        Colors.transparent,
      );
    }

    final currentMonth = find.text(monthFormat.format(now));
    expectDisabledGhost('Next month');
    await tester.tap(currentMonth);
    await tester.pumpAndSettle();
    expect(find.text('Select period'), findsOneWidget);
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('This year'), findsOneWidget);
    expect(find.text('Custom range'), findsOneWidget);
    expect(find.text('All time'), findsNothing);

    await tester.tap(find.text('This year'));
    await tester.pumpAndSettle();
    final currentYear = find.text(now.year.toString());
    expect(currentYear, findsOneWidget);
    expectDisabledGhost('Next year');
    await tester.tap(arrow('Previous year'));
    await tester.pumpAndSettle();
    expect(find.text((now.year - 1).toString()), findsOneWidget);
    expectRecentDates(
      DateTime(now.year - 1, 12, 27),
      DateTime(now.year - 1, 12, 31),
    );
    expect(find.text('Missed check-out'), findsOneWidget);
    await tester.tap(arrow('Next year'));
    await tester.pumpAndSettle();
    expect(currentYear, findsOneWidget);
    expectDisabledGhost('Next year');

    await tester.tap(currentYear);
    await tester.pumpAndSettle();
    await tester.tap(find.text('This month'));
    await tester.pumpAndSettle();
    expect(currentMonth, findsOneWidget);

    await tester.tap(arrow('Previous month'));
    await tester.pumpAndSettle();
    final previousMonthDate = DateTime(now.year, now.month - 1);
    final previousMonth = find.text(monthFormat.format(previousMonthDate));
    expect(previousMonth, findsOneWidget);
    final previousMonthEnd = DateTime(now.year, now.month, 0);
    expectRecentDates(
      DateTime(
        previousMonthEnd.year,
        previousMonthEnd.month,
        previousMonthEnd.day - 4,
      ),
      previousMonthEnd,
    );
    final callsBeforeCustom = client.calls.length;
    await tester.tap(previousMonth);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom range'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Select period'), findsOneWidget);
    expect(client.calls, hasLength(callsBeforeCustom));
    await tester.tap(find.text('Custom range'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final month = DateFormat('MMM', 'en').format(previousMonthDate);
    expect(
      find.text('3 $month – 7 $month ${previousMonthDate.year}'),
      findsOneWidget,
    );
    expect(arrow('Previous month'), findsNothing);
    expect(arrow('Next month'), findsNothing);
    expect(arrow('Previous year'), findsNothing);
    expect(arrow('Next year'), findsNothing);
    expectRecentDates(
      DateTime(previousMonthDate.year, previousMonthDate.month, 3),
      DateTime(previousMonthDate.year, previousMonthDate.month, 7),
    );
    expect(client.calls, hasLength(callsBeforeCustom + 6));
  });

  testWidgets(
    'View All reuses the period, shows every date and opens older records',
    (tester) async {
      hasHistoricalTransaction = true;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await openAttendance(tester);
      final now = DateTime.now();
      final previousMonth = DateTime(now.year, now.month - 1);
      final previousEnd = DateTime(now.year, now.month, 0);
      final monthLabel = DateFormat.yMMMM('en').format(previousMonth);
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(find.text(monthLabel), findsOneWidget);
      final recent = tester.widget<AttendanceRecentLogCard>(
        find.byType(AttendanceRecentLogCard),
      );
      expect(recent.dates, hasLength(5));
      final callsBeforeViewAll = client.calls.length;
      final viewAll = find.text('View All');
      await tester.ensureVisible(viewAll);
      await tester.tap(viewAll);
      await tester.pumpAndSettle();

      expect(find.byType(AttendanceLogPage), findsOneWidget);
      expect(find.byType(AttendanceDailyCard), findsNothing);
      expect(find.byType(AttendancePeriodSummaryCard), findsOneWidget);
      expect(find.text(monthLabel), findsOneWidget);
      expect(find.text('Attendance log'), findsOneWidget);
      expect(find.text('View All'), findsNothing);
      expect(client.calls, hasLength(callsBeforeViewAll));
      final full = tester.widget<AttendanceFullLogCard>(
        find.byType(AttendanceFullLogCard),
      );
      expect(full.data.dates.first, previousEnd);
      expect(full.data.dates.last, previousMonth);
      expect(full.data.dates, hasLength(previousEnd.day));
      expect(
        tester
            .widgetList<AttendanceLogRow>(find.byType(AttendanceLogRow))
            .length,
        lessThan(previousEnd.day),
      );

      final date = find.text(
        DateFormat('EEE, d MMM y', 'en').format(previousMonth),
      );
      await tester.scrollUntilVisible(
        date,
        400,
        scrollable: find.descendant(
          of: find.byType(AttendanceLogPage),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(date);
      await tester.pumpAndSettle();
      final dialog = find.byType(AppDialog);
      expect(
        find.descendant(
          of: dialog,
          matching: find.text('Regular shift · 08:00 – 17:00'),
        ),
        findsOneWidget,
      );
      final attachment = find.descendant(
        of: dialog,
        matching: find.byType(AttachmentButton),
      );
      expect(attachment, findsOneWidget);
      await tester.ensureVisible(attachment);
      await tester.tap(attachment);
      await tester.pumpAndSettle();
      expect(
        client.calls.where((call) => call.method == 'GET_BYTES').single.path,
        endsWith('/api/v1/file/download/historical.jpg'),
      );
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Request correction'));
      await tester.pumpAndSettle();
      expect(find.text('New Attendance Correction'), findsOneWidget);
      expect(
        tester.widget<AppDateFormField>(find.byType(AppDateFormField)).value,
        previousMonth,
      );
    },
  );

  testWidgets('View All period filter synchronizes with the overview', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await openAttendance(tester);
    await tester.ensureVisible(find.text('View All'));
    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    final previousMonth = DateTime(now.year, now.month - 1);
    final previousEnd = DateTime(now.year, now.month, 0);
    final full = tester.widget<AttendanceFullLogCard>(
      find.byType(AttendanceFullLogCard),
    );
    expect(full.data.dates, hasLength(previousEnd.day));
    expect(full.data.dates.last, previousMonth);
    final label = DateFormat.yMMMM('en').format(previousMonth);
    expect(find.text(label), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AttendanceLogPage), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, 700));
    await tester.pumpAndSettle();
    expect(find.byType(AttendanceDailyCard), findsOneWidget);
    expect(find.text(label), findsOneWidget);
    final recent = tester.widget<AttendanceRecentLogCard>(
      find.byType(AttendanceRecentLogCard),
    );
    expect(recent.dates, hasLength(5));
    expect(recent.dates.first, previousEnd);
  });

  testWidgets(
    'Calendar view shows only the selected daily card below the grid',
    (tester) async {
      hasHistoricalTransaction = true;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 1000);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await openAttendance(tester);
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View All'));
      await tester.tap(find.text('View All'));
      await tester.pumpAndSettle();

      final toggle = find.byWidgetPredicate(
        (widget) => widget is AppSegmentedControl,
      );
      expect(toggle, findsOneWidget);
      expect(tester.getSize(toggle), const Size(88, 46));
      expect(tester.takeException(), isNull);

      final callCount = client.calls.length;
      final now = DateTime.now();
      final first = DateTime(now.year, now.month - 1);
      final last = DateTime(now.year, now.month, 0);
      await tester.tap(find.byTooltip('Calendar view'));
      await tester.pumpAndSettle();
      final calendar = find.byType(AppCalendar);
      final card = find.byType(AttendanceDailyCard);
      expect(calendar, findsOneWidget);
      expect(card, findsOneWidget);
      expect(find.byType(AttendanceFullLogCard), findsNothing);
      expect(tester.widget<AttendanceDailyCard>(card).date, last);
      expect(
        tester.getTopLeft(card).dy,
        greaterThan(tester.getBottomLeft(calendar).dy),
      );

      final firstDay = find.descendant(of: calendar, matching: find.text('1'));
      await tester.ensureVisible(firstDay);
      await tester.tap(firstDay);
      await tester.pumpAndSettle();
      final selected = tester.widget<AttendanceDailyCard>(card);
      expect(selected.date, first);
      expect(selected.record.checkIn, isNotNull);
      expect(selected.record.shift?.name, 'Regular shift');
      final badge = find.descendant(
        of: card,
        matching: find.widgetWithText(AppBadge, 'Missed check-out'),
      );
      expect(badge, findsOneWidget);
      expect(
        tester.widget<AppBadge>(badge).backgroundColor,
        AppColors.light.destructiveSoft,
      );
      expect(
        tester.widget<AppBadge>(badge).foregroundColor,
        AppColors.light.destructiveText,
      );
      expect(
        find.descendant(of: card, matching: find.text('Checked in')),
        findsNothing,
      );
      expect(
        find.descendant(of: card, matching: find.text('Checked out')),
        findsNothing,
      );
      expect(client.calls, hasLength(callCount));

      final secondDay = find.descendant(of: calendar, matching: find.text('2'));
      await tester.tap(secondDay);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: card,
          matching: find.widgetWithText(AppBadge, 'No record'),
        ),
        findsOneWidget,
      );
      await tester.tap(firstDay);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('List view'));
      await tester.pumpAndSettle();
      expect(find.byType(AttendanceFullLogCard), findsOneWidget);
      expect(calendar, findsNothing);
      await tester.tap(find.byTooltip('Calendar view'));
      await tester.pumpAndSettle();
      expect(tester.widget<AttendanceDailyCard>(card).date, first);
      expect(client.calls, hasLength(callCount));

      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.byType(AppDialog), findsOneWidget);
      expect(
        find.widgetWithText(AppButton, 'Request correction'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Calendar displays its own loading layout before data arrives', (
    tester,
  ) async {
    final today = DateTime(2026, 12, 19);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...TimeAttendanceLocalizations.localizationsDelegates,
        ],
        supportedLocales: TimeAttendanceLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: AttendanceCalendarLogCard(
              today: today,
              period: AttendanceSummaryPeriod.month(today),
              data: null,
              selectedDate: null,
              onDateSelected: (_) {},
              onRecordTap: (_, _) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(AppCalendar), findsOneWidget);
    expect(find.byType(AttendanceDailyCard), findsOneWidget);
    expect(
      tester.widget<AppCalendar>(find.byType(AppCalendar)).onDateSelected,
      isNull,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('recent dates are capped by the selected period and today', () {
    final today = DateTime(2026, 12, 3);
    expect(AttendanceSummaryPeriod.month(today).recentDates(today), [
      DateTime(2026, 12, 3),
      DateTime(2026, 12, 2),
      DateTime(2026, 12, 1),
    ]);
    expect(AttendanceSummaryPeriod.year(today).recentDates(today), [
      DateTime(2026, 12, 3),
      DateTime(2026, 12, 2),
      DateTime(2026, 12, 1),
      DateTime(2026, 11, 30),
      DateTime(2026, 11, 29),
    ]);
    final custom = AttendanceSummaryPeriod.custom(
      DateTimeRange(start: DateTime(2026, 11, 10), end: DateTime(2026, 11, 11)),
    );
    expect(custom.recentDates(today), [
      DateTime(2026, 11, 11),
      DateTime(2026, 11, 10),
    ]);
  });

  testWidgets(
    'loads the approved flex shift when there is no transaction today',
    (tester) async {
      hasTransactions = false;
      await openAttendance(tester);

      expect(find.text('Not checked in'), findsOneWidget);
      expect(find.text('Approved flex shift'), findsOneWidget);
      expect(todayScheduleCalls(), isEmpty);
      expect(
        client.calls
            .singleWhere(
              (call) =>
                  call.path.endsWith('/getbyemployeeworkflowstatusanddate'),
            )
            .values['workflowStatus'],
        ['APPROVED'],
      );
    },
  );

  testWidgets('falls back to schedule when a transaction has no shift', (
    tester,
  ) async {
    transactionHasShift = false;
    await openAttendance(tester);

    expect(find.text('Checked in'), findsOneWidget);
    expect(find.text('Plaza Aminta'), findsOneWidget);
    expect(find.text('Approved flex shift'), findsOneWidget);
    expect(todayScheduleCalls(), isEmpty);
  });

  testWidgets('uses the employee schedule when no approved flex shift exists', (
    tester,
  ) async {
    hasTransactions = false;
    hasApprovedFlex = false;
    await openAttendance(tester);

    expect(find.text('Not checked in'), findsOneWidget);
    expect(find.text('Regular shift'), findsOneWidget);
    expect(todayScheduleCalls(), isEmpty);
  });

  testWidgets('Today loads its schedule when refreshing a historical period', (
    tester,
  ) async {
    await openAttendance(tester);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(todayScheduleCalls(), isEmpty);

    final refresh = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    await refresh.onRefresh();
    await tester.pumpAndSettle();

    final card = tester.widget<AttendanceDailyCard>(
      find.byType(AttendanceDailyCard),
    );
    expect(card.record.shift?.name, 'Approved flex shift');
    expect(todayScheduleCalls(), hasLength(2));
    expect(card.record.checkIn, isNotNull);
  });

  testWidgets('Today can load its schedule if the period calendar fails', (
    tester,
  ) async {
    calendarFails = true;
    await openAttendance(tester);
    final card = tester.widget<AttendanceDailyCard>(
      find.byType(AttendanceDailyCard),
    );
    expect(card.record.shift?.name, 'Approved flex shift');
    expect(card.record.checkIn, isNotNull);
    expect(card.scheduleFailed, isFalse);
    expect(todayScheduleCalls(), hasLength(2));
  });

  testWidgets('day off appears once in the shift strip', (tester) async {
    hasTransactions = false;
    hasApprovedFlex = false;
    regularDayOff = true;
    await openAttendance(tester);

    expect(
      find.descendant(
        of: find.byType(AttendanceDailyCard),
        matching: find.text('Day off'),
      ),
      findsOneWidget,
    );
    expect(find.text('Not checked in'), findsOneWidget);
  });

  testWidgets('shows Checked out after a check-out transaction', (
    tester,
  ) async {
    hasCheckOut = true;
    await openAttendance(tester);

    expect(find.text('Checked out'), findsOneWidget);
    expect(find.text('Client site'), findsOneWidget);
    expect(find.text('Jalan Sudirman'), findsOneWidget);
    expect(find.text('Plaza Aminta'), findsNothing);
    expect(find.text('Jalan TB Simatupang'), findsNothing);
  });

  testWidgets(
    'recent log opens daily details and passes the selected date to Correction',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await openAttendance(tester);
      await tester.drag(find.byType(ListView), const Offset(0, -320));
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final dateFormat = DateFormat('EEE, d MMM y', 'en');
      final todayLabel = find.text(dateFormat.format(today));
      await tester.ensureVisible(todayLabel);
      await tester.tap(todayLabel);
      await tester.pumpAndSettle();

      final dialog = find.byType(AppDialog);
      expect(dialog, findsOneWidget);
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining('Approved flex shift ·'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Plaza Aminta')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Working location')),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Location')),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Jalan TB Simatupang')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('In progress')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Attachment')),
        findsNWidgets(2),
      );
      expect(
        find.descendant(of: dialog, matching: find.text('No attachments')),
        findsNWidgets(2),
      );
      expect(attendanceCalls(), hasLength(2));

      await tester.tap(find.widgetWithText(AppButton, 'Close'));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);

      final yesterdayLabel = find.text(dateFormat.format(yesterday));
      await tester.ensureVisible(yesterdayLabel);
      await tester.tap(yesterdayLabel);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: dialog, matching: find.text('No record')),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(AppButton, 'Request correction'));
      await tester.pumpAndSettle();

      expect(find.text('New Attendance Correction'), findsOneWidget);
      expect(
        tester.widget<AppDateFormField>(find.byType(AppDateFormField)).value,
        yesterday,
      );
      expect(
        client.calls
            .lastWhere((call) => call.path.endsWith('/api/v1/attendance'))
            .values['attendanceDate'],
        yesterday.toIso8601String().split('T').first,
      );
    },
  );

  testWidgets('recent log uses scheduled shift and approved correction', (
    tester,
  ) async {
    hasApprovedCorrection = true;
    hasAttachments = true;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await openAttendance(tester);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final log = tester.widget<AttendanceRecentLogCard>(
      find.byType(AttendanceRecentLogCard),
    );
    final record = log.records[today]!.record;
    expect(record.shift?.name, 'Approved flex shift');
    expect(
      record.checkOut,
      DateTime.parse(
        '${today.toIso8601String().split('T').first}T17:10:00+07:00',
      ).toLocal(),
    );
    expect(record.checkInAttachments.single.name, 'check-in.jpg');
    expect(record.status, AttendanceRecordStatus.checkedOut);
    expect(find.text('Checked in'), findsOneWidget);
    await tester.tap(find.text(DateFormat('EEE, d MMM y', 'en').format(today)));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppDialog),
        matching: find.text('Approved flex shift · 09:00 – 18:00'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(AppDialog), matching: find.text('17:10')),
      findsOneWidget,
    );
  });

  testWidgets('holiday badge follows the employee schedule override', (
    tester,
  ) async {
    final holiday = DateTime(2026, 12, 25);
    final workingHoliday = DateTime(2026, 12, 26);
    final dayOff = DateTime(2026, 12, 27);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: [
          AppLocalizations.delegate,
          RequestLocalizations.delegate,
          ...TimeAttendanceLocalizations.localizationsDelegates,
        ],
        supportedLocales: TimeAttendanceLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => AttendanceRecentLogCard(
              today: DateTime(2026, 12, 28),
              dates: [dayOff, workingHoliday, holiday],
              records: {
                dayOff: const AttendanceLogEntry(
                  record: AttendanceRecord(
                    shift: AttendanceShift(dayOff: true),
                  ),
                ),
                workingHoliday: AttendanceLogEntry(
                  holiday: const AttendanceHoliday(
                    isObserved: false,
                    description: 'Working holiday',
                  ),
                  record: AttendanceRecord(
                    shift: AttendanceShift(
                      name: 'Regular shift',
                      scheduledCheckIn: DateTime(2026, 12, 26, 8),
                      scheduledCheckOut: DateTime(2026, 12, 26, 17),
                    ),
                  ),
                ),
                holiday: const AttendanceLogEntry(
                  holiday: AttendanceHoliday(
                    isObserved: true,
                    description: 'Christmas Day',
                  ),
                ),
              },
              onRecordTap: (date, entry) => AttendanceLogDialog.show(
                context,
                date: date,
                today: DateTime(2026, 12, 28),
                record: entry.record,
                holiday: entry.holiday,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBadge, 'Public holiday'), findsOneWidget);
    expect(find.widgetWithText(AppBadge, 'Day off'), findsOneWidget);
    expect(find.widgetWithText(AppBadge, 'No record'), findsOneWidget);
    expect(find.text('Christmas Day'), findsOneWidget);
    expect(find.text('Working holiday'), findsOneWidget);
    expect(find.text('Regular shift · 08:00 – 17:00'), findsOneWidget);
    expect(find.text('In: —  Out: —'), findsOneWidget);
    await tester.tap(find.text('Fri, 25 Dec 2026'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppDialog),
        matching: find.text('Christmas Day'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'recent log shows shift name, scheduled hours and overnight actual times',
    (tester) async {
      final date = DateTime(2026, 12, 18);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...TimeAttendanceLocalizations.localizationsDelegates,
          ],
          supportedLocales: TimeAttendanceLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => AttendanceRecentLogCard(
                today: date,
                dates: [date],
                records: {
                  date: AttendanceLogEntry(
                    record: AttendanceRecord(
                      checkInTransaction: AttendanceTransaction(
                        time: DateTime(2026, 12, 18, 21, 55),
                      ),
                      checkOutTransaction: AttendanceTransaction(
                        time: DateTime(2026, 12, 19, 6, 5),
                      ),
                      shift: AttendanceShift(
                        name: 'Night shift',
                        scheduledCheckIn: DateTime(2026, 12, 18, 22),
                        scheduledCheckOut: DateTime(2026, 12, 19, 6),
                        crossDay: true,
                      ),
                    ),
                  ),
                },
                onRecordTap: (selected, entry) => AttendanceLogDialog.show(
                  context,
                  date: selected,
                  today: date,
                  record: entry.record,
                  holiday: entry.holiday,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Night shift · 22:00 – 06:00 (+1 day)'), findsOneWidget);
      expect(find.text('In: 21:55  Out: 06:05 (+1 day)'), findsOneWidget);
      await tester.tap(find.text('Fri, 18 Dec 2026'));
      await tester.pumpAndSettle();
      final dialog = find.byType(AppDialog);
      expect(
        find.descendant(
          of: dialog,
          matching: find.text('Night shift · 22:00 – 06:00 (+1 day)'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('06:05 (+1 day)')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'attendance attachments download only when their own icon is opened',
    (tester) async {
      hasCheckOut = true;
      hasAttachments = true;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await openAttendance(tester);
      await tester.drag(find.byType(ListView), const Offset(0, -320));
      await tester.pumpAndSettle();
      final todayLabel = find.text(
        DateFormat('EEE, d MMM y', 'en').format(DateTime.now()),
      );
      await tester.ensureVisible(todayLabel);
      await tester.tap(todayLabel);
      await tester.pumpAndSettle();

      final dialog = find.byType(AppDialog);
      final checkInLocation = find.descendant(
        of: dialog,
        matching: find.text('Plaza Aminta'),
      );
      final checkOutLocation = find.descendant(
        of: dialog,
        matching: find.text('Client site'),
      );
      expect(checkInLocation, findsOneWidget);
      expect(checkOutLocation, findsOneWidget);
      expect(
        find.descendant(of: dialog, matching: find.text('Jalan TB Simatupang')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Jalan Sudirman')),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(checkInLocation).dy,
        lessThan(tester.getTopLeft(checkOutLocation).dy),
      );
      final buttons = find.byType(AttachmentButton);
      expect(buttons, findsNWidgets(2));
      expect(
        find.descendant(of: buttons, matching: find.byIcon(Icons.attach_file)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: buttons,
          matching: find.byIcon(Icons.chevron_right),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('View')),
        findsNWidgets(2),
      );
      expect(client.calls.where((call) => call.method == 'GET_BYTES'), isEmpty);

      await tester.ensureVisible(buttons.first);
      await tester.tap(buttons.first);
      await tester.pumpAndSettle();
      expect(
        client.calls.where((call) => call.method == 'GET_BYTES').single.path,
        endsWith('/api/v1/file/download/check-in.jpg'),
      );
      expect(find.byIcon(Icons.file_download_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(buttons.last);
      await tester.tap(buttons.last);
      await tester.pumpAndSettle();
      final downloads = client.calls
          .where((call) => call.method == 'GET_BYTES')
          .toList();
      expect(downloads, hasLength(2));
      expect(
        downloads.last.path,
        endsWith('/api/v1/media/downloadByName/check-out.png'),
      );
    },
  );

  testWidgets(
    'coordinates in a previously loaded record are hidden in both location views',
    (tester) async {
      final date = DateTime(2026, 12, 19);
      const coordinates = '-6.1234567,106.1234567';
      final transaction = AttendanceTransaction(
        time: date,
        workingLocation: 'Office',
        location: coordinates,
      );
      final record = AttendanceRecord(
        checkInTransaction: transaction,
        latestTransaction: transaction,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...TimeAttendanceLocalizations.localizationsDelegates,
          ],
          supportedLocales: TimeAttendanceLocalizations.supportedLocales,
          home: Scaffold(
            body: AttendanceDailyCard(
              title: "Today",
              date: date,
              record: record,
            ),
          ),
        ),
      );
      expect(find.text('Office'), findsOneWidget);
      expect(find.text(coordinates), findsNothing);
      final context = tester.element(find.byType(AttendanceDailyCard));
      final dialog = AttendanceLogDialog.show(
        context,
        date: date,
        today: date,
        record: record,
      );
      await tester.pumpAndSettle();
      final locationRows = find.descendant(
        of: find.byType(AppDialog),
        matching: find.widgetWithText(AppSummaryFieldRow, 'Location'),
      );
      expect(locationRows, findsNWidgets(2));
      for (final row in tester.widgetList<AppSummaryFieldRow>(locationRows)) {
        expect(row.value, '—');
      }
      expect(find.text(coordinates), findsNothing);
      await tester.tap(find.widgetWithText(AppButton, 'Close'));
      await tester.pumpAndSettle();
      await dialog;
    },
  );
}
