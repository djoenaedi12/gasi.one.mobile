import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/domain/entities/attendance_correction_type.dart';
import 'package:gasione_plugin_time_attendance/src/localization/l10n/time_attendance_localizations.dart';
import 'package:gasione_plugin_time_attendance/src/time_attendance_feature_module.dart';
import 'package:gasione_plugin_time_attendance/src/time_attendance_routes.dart';

import '../../support/attendance_test_api.dart';
import 'attendance_correction_fixture.dart';

Object? _respond(AttendanceApiCall call) {
  final path = Uri.parse(call.path).path;
  if (call.method == 'POST' && path == '$correctionEndpoint/approval') {
    return null;
  }
  if (call.method == 'POST' || call.method == 'PUT') {
    return correctionJson(
      status: call.values['workflow_status'] as String,
      correctionType: call.values['correction_type'] as String?,
      checkIn: call.values['check_in'] as String?,
      checkOut: call.values['check_out'] as String?,
    );
  }
  switch (path) {
    case correctionEndpoint:
      return attendanceTestPage([
        correctionJson(checkOut: '2026-12-08 05:00:00'),
      ]);
    case '$correctionEndpoint/approval/pending':
      return attendanceTestPage([
        correctionJson(
          id: 12,
          status: 'APPROVAL_PROCESS',
          correctionType: 'CHECK_OUT',
          checkIn: null,
        ),
      ]);
    case '$correctionEndpoint/11':
      return correctionJson();
    case '$correctionEndpoint/12':
      return correctionJson(
        id: 12,
        status: 'APPROVAL_PROCESS',
        correctionType: 'CHECK_OUT',
        checkIn: null,
      );
    case '$correctionEndpoint/approval/happy/flow/11':
    case '$correctionEndpoint/approval/happy/flow/12':
      return [
        {
          'nodeId': 41,
          'nodeName': 'Applicant',
          'ownerName': 'Employee',
          'ownerCount': 1,
          'status': 'Passed',
        },
        {
          'nodeId': 51,
          'nodeName': 'Manager',
          'ownerName': 'Reviewer',
          'ownerCount': 1,
          'status': 'Waiting',
        },
      ];
    case '/api/v1/customfield':
      return attendanceTestPage([]);
    case '/api/v1/workflow/node/getoverridenode':
      return [
        {
          'id': 51,
          'name': 'Manager',
          'editable': false,
          'node_owner_type': 'EMPLOYEE',
          'node_owners': [
            {'owner_id': 8},
          ],
        },
      ];
    case '/api/v1/employee':
      return attendanceTestPage([
        {'id': 8, 'name': 'Reviewer', 'code': 'E008', 'version': 5},
      ]);
    case '/api/v1/attendance':
      final date = DateTime.parse(call.values['attendanceDate'] as String);
      final employeeId = call.values['employee.id'];
      return attendanceTestPage([
        {
          'attendance_date': call.values['attendanceDate'],
          'attendance_status': 'CHECK_IN',
          'attendance_record': DateTime(
            date.year,
            date.month,
            date.day,
            21,
            50,
          ).toUtc().toIso8601String(),
          'employee': {'id': employeeId},
        },
        {
          'attendance_date': call.values['attendanceDate'],
          'attendance_status': 'CHECK_OUT',
          'attendance_record': DateTime(
            date.year,
            date.month,
            date.day + 1,
            5,
            50,
          ).toUtc().toIso8601String(),
          'employee': {'id': employeeId},
        },
      ]);
    case '/api/v1/employee/subordinate':
      return attendanceTestPage([
        {'id': 9, 'name': 'Colleague', 'code': 'E009', 'version': 1},
      ]);
    default:
      throw StateError('Unexpected API path $path');
  }
}

Future<AttendanceTestApi> _openWorkspace(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final client = AttendanceTestApi(respond: _respond);
  addTearDown(client.close);
  final context = AttendanceTestContext();
  final api = RequestApi(client: client, context: context, headers: () => {});
  final module = TimeAttendanceFeatureModule(api: api, context: context);
  await tester.pumpWidget(
    PickerScope(
      launcher: PickerRegistry([
        attachmentPicker(),
        ...referencePickers(module.references),
      ]),
      child: MaterialApp(
        theme: AppTheme.light(),
        builder: AppLoading.init(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AppLocalizations.delegate,
          RequestLocalizations.delegate,
          TimeAttendanceLocalizations.delegate,
        ],
        supportedLocales: TimeAttendanceLocalizations.supportedLocales,
        onGenerateRoute: (settings) {
          final path = Uri.tryParse(settings.name ?? '')?.path;
          final builder = module.routes[path];
          return builder == null
              ? null
              : MaterialPageRoute<void>(settings: settings, builder: builder);
        },
        home: Builder(builder: module.routes[TimeAttendanceRoutes.correction]!),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return client;
}

Future<void> _pickDay(WidgetTester tester, String day) async {
  await tester.tap(find.text(day));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> _pickDateTime(
  WidgetTester tester,
  String label,
  String day,
  String hour,
) async {
  final field = find.byWidgetPredicate(
    (widget) => widget is AppPickerFormField<DateTime> && widget.label == label,
  );
  final button = find.descendant(of: field, matching: find.byType(InkWell));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
  await _pickDay(tester, day);
  final dialog = find.byType(TimePickerDialog);
  expect(
    tester.widget<TimePickerDialog>(dialog).initialEntryMode,
    TimePickerEntryMode.dial,
  );
  await tester.tap(
    find.descendant(
      of: dialog,
      matching: find.byTooltip(
        MaterialLocalizations.of(tester.element(dialog))
            .inputTimeModeButtonLabel,
      ),
    ),
  );
  await tester.pumpAndSettle();
  final inputs = find.descendant(of: dialog, matching: find.byType(TextField));
  expect(inputs, findsNWidgets(2));
  await tester.enterText(inputs.at(0), hour);
  await tester.enterText(inputs.at(1), '00');
  await tester.tap(find.descendant(of: dialog, matching: find.text('OK')));
  await tester.pumpAndSettle();
}

Future<void> _pickOverrideApprover(WidgetTester tester) async {
  final field = find.byWidgetPredicate(
    (widget) =>
        widget is AppPickerFormField<EmployeeIdentity> &&
        widget.label == 'Manager',
  );
  await tester.ensureVisible(field);
  await tester.tap(find.descendant(of: field, matching: find.byType(InkWell)));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Reviewer'));
  await tester.pumpAndSettle();
}

Future<void> _dismissResult(WidgetTester tester, String title) async {
  final result = tester.widget<AppResultContent>(find.byType(AppResultContent));
  expect(result.title, title);
  expect(result.status, AppResultStatus.success);
  await tester.tap(find.widgetWithText(AppButton, 'Done'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Correction type multi-select filters are independent on each tab',
    (tester) async {
      final client = await _openWorkspace(tester);
      final typeChip = find.widgetWithText(
        RequestFilterChip,
        'Correction type',
      );
      final selectedChip = find.widgetWithText(
        RequestFilterChip,
        'Correction type · 2',
      );
      final checkIn = find.widgetWithText(AppCheckboxFormField, 'Check-in');
      final checkOut = find.widgetWithText(AppCheckboxFormField, 'Check-out');
      final both = find.widgetWithText(
        AppCheckboxFormField,
        'Check-in and check-out',
      );
      Future<void> openPicker(Finder chip) async {
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }

      Map<String, Object?> latestList(String endpoint) => client.calls
          .lastWhere(
            (call) => call.path.endsWith(endpoint) && call.values['size'] != 1,
          )
          .values;
      const approvalEndpoint = '$correctionEndpoint/approval/pending';

      await openPicker(typeChip);
      expect(both, findsOneWidget);
      await tester.tap(checkIn);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppButton, 'Apply (1)'), findsOneWidget);
      await tester.tap(checkOut);
      await tester.pumpAndSettle();
      expect(
        latestList(correctionEndpoint),
        isNot(contains('correctionType.in')),
      );
      await tester.tap(find.widgetWithText(AppButton, 'Apply (2)'));
      await tester.pumpAndSettle();
      expect(latestList(correctionEndpoint)['correctionType.in'], [
        'CHECK_IN',
        'CHECK_OUT',
      ]);
      await openPicker(selectedChip);
      expect(tester.widget<AppCheckboxFormField>(checkIn).value, isTrue);
      expect(tester.widget<AppCheckboxFormField>(checkOut).value, isTrue);
      await tester.tap(checkIn);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(latestList(correctionEndpoint)['correctionType.in'], [
        'CHECK_IN',
        'CHECK_OUT',
      ]);

      await tester.tap(find.text('Approvals'));
      await tester.pumpAndSettle();
      await openPicker(typeChip);
      expect(tester.widget<AppCheckboxFormField>(checkIn).value, isFalse);
      await tester.tap(checkOut);
      await tester.pumpAndSettle();
      await tester.tap(both);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Apply (2)'));
      await tester.pumpAndSettle();
      expect(latestList(approvalEndpoint)['correctionType.in'], [
        'CHECK_OUT',
        'BOTH',
      ]);
      await openPicker(selectedChip);
      await tester.tap(find.widgetWithText(AppButton, 'Clear'));
      await tester.pumpAndSettle();
      expect(
        latestList(approvalEndpoint),
        isNot(contains('correctionType.in')),
      );
      expect(latestList(correctionEndpoint)['correctionType.in'], [
        'CHECK_IN',
        'CHECK_OUT',
      ]);
      expect(
        client.calls.where((call) => call.values['size'] == 1),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'calendar opens a predated form and recorded attendance follows date and assignee',
    (tester) async {
      final client = await _openWorkspace(tester);
      final now = DateTime.now();
      final date = DateTime(now.year, now.month, 7);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.pushNamed<void>(TimeAttendanceRoutes.correctionFormFor(date)),
      );
      await tester.pumpAndSettle();
      final dateField = find.byType(AppDateFormField);
      expect(tester.widget<AppDateFormField>(dateField).value, date);
      expect(find.text('Recorded attendance'), findsOneWidget);
      expect(find.text('21:50'), findsOneWidget);
      expect(find.text('05:50 (+1 day)'), findsOneWidget);
      List<AttendanceApiCall> lookups() => client.calls
          .where((call) => call.path.endsWith('/api/v1/attendance'))
          .toList();
      expect(lookups(), hasLength(1));
      expect(lookups().last.values['employee.id'], 7);
      expect(
        lookups().last.values['attendanceDate'],
        date.toIso8601String().split('T').first,
      );
      final checkIn = find.byWidgetPredicate(
        (widget) =>
            widget is AppPickerFormField<DateTime> &&
            widget.label == 'Check-in',
      );
      expect(
        tester.widget<AppPickerFormField<DateTime>>(checkIn).value,
        isNull,
      );

      await tester.tap(
        find.descendant(of: dateField, matching: find.byType(InkWell)),
      );
      await tester.pumpAndSettle();
      await _pickDay(tester, '8');
      expect(lookups(), hasLength(2));
      expect(
        lookups().last.values['attendanceDate'],
        DateTime(now.year, now.month, 8).toIso8601String().split('T').first,
      );
      await tester.tap(find.byType(AppSwitch));
      await tester.pumpAndSettle();
      expect(find.text('Recorded attendance'), findsNothing);
      final assignee = find.byWidgetPredicate(
        (widget) =>
            widget is AppPickerFormField<EmployeeIdentity> &&
            widget.label == 'Assignee',
      );
      await tester.tap(
        find.descendant(of: assignee, matching: find.byType(InkWell)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Colleague'));
      await tester.pumpAndSettle();
      expect(lookups(), hasLength(3));
      expect(lookups().last.values['employee.id'], 9);
      expect(find.text('Recorded attendance'), findsOneWidget);
    },
  );

  testWidgets('correction type controls visible and required timestamps', (
    tester,
  ) async {
    final client = await _openWorkspace(tester);
    await tester.tap(find.text('New Attendance Correction'));
    await tester.pumpAndSettle();
    final typeField = find.byType(AppPickerFormField<AttendanceCorrectionType>);
    final checkIn = find.byWidgetPredicate(
      (widget) =>
          widget is AppPickerFormField<DateTime> && widget.label == 'Check-in',
    );
    final checkOut = find.byWidgetPredicate(
      (widget) =>
          widget is AppPickerFormField<DateTime> && widget.label == 'Check-out',
    );
    final submit = find.widgetWithText(AppButton, 'Submit');
    Future<void> selectType(String label) async {
      final button = find.descendant(
        of: typeField,
        matching: find.byType(InkWell),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      final surface = find
          .descendant(
            of: find.byType(AppDialog),
            matching: find.byType(Material),
          )
          .first;
      expect(tester.getSize(surface).height, lessThan(300));
      await tester.tap(
        find.descendant(of: find.byType(AppDialog), matching: find.text(label)),
      );
      await tester.pumpAndSettle();
    }

    expect(
      tester
          .widget<AppPickerFormField<AttendanceCorrectionType>>(typeField)
          .value,
      AttendanceCorrectionType.both,
    );
    expect(checkIn, findsOneWidget);
    expect(checkOut, findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AppDateFormField),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    await _pickDay(tester, '7');
    await selectType('Check-out');
    expect(checkIn, findsNothing);
    expect(
      tester.widget<AppPickerFormField<DateTime>>(checkOut).requiredIndicator,
      isTrue,
    );
    await _pickDateTime(tester, 'Check-out', '8', '06');
    final reason = find.byWidgetPredicate(
      (widget) => widget is AppTextFormField && widget.label == 'Reason',
    );
    final input = find.descendant(
      of: reason,
      matching: find.byType(TextFormField),
    );
    await tester.ensureVisible(input);
    await tester.enterText(input, 'Missed check-out');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(submit).onPressed, isNotNull);
    await selectType('Check-in');
    expect(checkOut, findsNothing);
    expect(
      tester.widget<AppPickerFormField<DateTime>>(checkIn).requiredIndicator,
      isTrue,
    );
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    await selectType('Check-in and check-out');
    expect(checkIn, findsOneWidget);
    expect(checkOut, findsOneWidget);
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    await selectType('Check-out');
    expect(tester.widget<AppButton>(submit).onPressed, isNotNull);
    await _pickOverrideApprover(tester);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    final payload = client.calls
        .singleWhere((call) => call.method == 'POST')
        .values;
    expect(payload['correction_type'], 'CHECK_OUT');
    expect(payload['check_in'], isNull);
    expect(payload['check_out'], endsWith('06:00:00'));
    await _dismissResult(tester, 'Submitted');
  });

  testWidgets('creates a correction with full check-in and check-out dates', (
    tester,
  ) async {
    final client = await _openWorkspace(tester);
    await tester.tap(find.text('New Attendance Correction'));
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(AppButton, 'Submit');
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    expect(find.text('Approval flow'), findsOneWidget);
    expect(find.text('Save draft'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(AppDateFormField),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    await _pickDay(tester, '7');
    await _pickDateTime(tester, 'Check-in', '7', '22');
    await _pickDateTime(tester, 'Check-out', '7', '06');
    expect(find.text('Check-out must be after check-in'), findsOneWidget);
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    await _pickDateTime(tester, 'Check-out', '8', '06');
    expect(find.text('Check-out must be after check-in'), findsNothing);
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    final reason = find.byWidgetPredicate(
      (widget) => widget is AppTextFormField && widget.label == 'Reason',
    );
    expect(tester.widget<AppTextFormField>(reason).requiredIndicator, isTrue);
    final reasonInput = find.descendant(
      of: reason,
      matching: find.byType(TextFormField),
    );
    await tester.ensureVisible(reasonInput);
    await tester.enterText(reasonInput, '   ');
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    await tester.enterText(reasonInput, 'Missed check-out');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(submit).onPressed, isNotNull);
    await _pickOverrideApprover(tester);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    final save = client.calls.singleWhere((call) => call.method == 'POST');
    expect(save.path, endsWith(correctionEndpoint));
    expect(save.values['workflow_status'], 'SUBMITTED');
    expect(save.values['correction_type'], 'BOTH');
    expect(save.values['description'], 'Missed check-out');
    final attendanceDate = DateTime.parse(
      save.values['attendance_date'] as String,
    );
    expect(
      save.values['check_in'],
      '${save.values['attendance_date']} 22:00:00',
    );
    final checkOut = DateTime.parse(save.values['check_out'] as String);
    expect(
      checkOut,
      DateTime(
        attendanceDate.year,
        attendanceDate.month,
        attendanceDate.day + 1,
        6,
      ),
    );
    await _dismissResult(tester, 'Submitted');
  });

  testWidgets(
    'summary and detail reload data and edit preserves overnight times',
    (tester) async {
      final client = await _openWorkspace(tester);
      int detailLoads() => client.calls
          .where(
            (call) =>
                call.method == 'GET' &&
                call.path.endsWith('$correctionEndpoint/11'),
          )
          .length;
      expect(
        find.text('Check-in and check-out · 22:00 – 05:00 (+1 day)'),
        findsOneWidget,
      );
      await tester.tap(find.text('AC-0011'));
      await tester.pumpAndSettle();
      expect(detailLoads(), 1);
      expect(find.text('06:00 (+1 day)'), findsOneWidget);
      expect(find.text('Reviewer'), findsOneWidget);
      await tester.tap(find.text('View details'));
      await tester.pumpAndSettle();
      expect(detailLoads(), 2);
      expect(find.text('8 Dec 2026 · 06:00 (+1 day)'), findsOneWidget);
      expect(find.byType(AppPickerFormField<DateTime>), findsNothing);
      expect(find.widgetWithText(AppButton, 'Cancel request'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      if (find.byTooltip('Edit Attendance Correction').evaluate().isEmpty) {
        await tester.tap(find.text('AC-0011'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('Edit Attendance Correction'));
      await tester.pumpAndSettle();
      expect(find.text('8 Dec 2026 · 06:00 (+1 day)'), findsOneWidget);
      final submit = find.widgetWithText(AppButton, 'Submit');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      final save = client.calls.singleWhere((call) => call.method == 'PUT');
      expect(save.path, endsWith('$correctionEndpoint/11'));
      expect(save.values['version'], 4);
      expect(save.values['check_out'], '2026-12-08 06:00:00');
      await _dismissResult(tester, 'Submitted');
    },
  );

  testWidgets('approval uses the same correction workflow and direct approve', (
    tester,
  ) async {
    final client = await _openWorkspace(tester);
    await tester.tap(find.text('Approvals'));
    await tester.pumpAndSettle();
    expect(find.text('Check-out · 06:00 (+1 day)'), findsOneWidget);
    await tester.tap(find.text('AC-0012'));
    await tester.pumpAndSettle();
    final summaryFields = find.byType(AppSummaryFields);
    expect(
      find.descendant(
        of: summaryFields,
        matching: find.text('Correction type'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: summaryFields, matching: find.text('Check-in')),
      findsNothing,
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Approve'));
    await tester.pumpAndSettle();
    final command = client.calls.singleWhere((call) => call.method == 'POST');
    expect(command.path, endsWith('$correctionEndpoint/approval'));
    expect(command.values['workflow_status'], 'APPROVED');
    expect(command.values['workflow'], correctionJson()['workflow']);
    expect(command.values['remark'], isEmpty);
    await _dismissResult(tester, 'Approved');
  });
}
