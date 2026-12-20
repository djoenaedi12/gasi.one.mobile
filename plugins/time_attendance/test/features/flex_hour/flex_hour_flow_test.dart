import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_time_attendance/src/localization/l10n/time_attendance_localizations.dart';
import 'package:gasione_plugin_time_attendance/src/time_attendance_feature_module.dart';
import 'package:gasione_plugin_time_attendance/src/time_attendance_routes.dart';

import '../../support/attendance_test_api.dart';
import 'flex_hour_fixture.dart';

Object? _respond(AttendanceApiCall call) {
  final path = Uri.parse(call.path).path;
  if (call.method == 'POST' && path == '$flexHourEndpoint/approval') {
    return null;
  }
  if (call.method == 'POST' || call.method == 'PUT') {
    return flexHourJson(status: call.values['workflow_status'] as String);
  }
  switch (path) {
    case flexHourEndpoint:
      return attendanceTestPage([flexHourJson(shiftName: 'Summary shift')]);
    case '$flexHourEndpoint/approval/pending':
      return attendanceTestPage([
        flexHourJson(
          id: 12,
          status: 'APPROVAL_PROCESS',
          shiftName: 'Night schedule',
          crossDay: true,
        ),
      ]);
    case '$flexHourEndpoint/11':
      return flexHourJson(shiftName: 'Fresh shift', crossDay: true);
    case '$flexHourEndpoint/12':
      return flexHourJson(
        id: 12,
        status: 'APPROVAL_PROCESS',
        shiftName: 'Night schedule',
        crossDay: true,
      );
    case '$flexHourEndpoint/approval/happy/flow/11':
    case '$flexHourEndpoint/approval/happy/flow/12':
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
          'version': 3,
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
    case '/api/v1/shift':
      return attendanceTestPage([
        {
          'id': 4,
          'name': 'Night shift',
          'version': 9,
          'show_in_request': true,
          'schedule_in': '22:00:00',
          'schedule_out': '06:00:00',
          'cross_day': true,
        },
        if (call.values['showInRequest'] != true)
          {
            'id': 5,
            'name': 'Previous shift',
            'version': 2,
            'show_in_request': false,
            'schedule_in': '08:00:00',
            'schedule_out': '17:00:00',
            'cross_day': false,
          },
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
        home: Builder(builder: module.routes[TimeAttendanceRoutes.flexHour]!),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return client;
}

Future<void> _pickShift(WidgetTester tester) async {
  final picker = find.descendant(
    of: find.byType(AppPickerFormField<RequestReference>),
    matching: find.byType(InkWell),
  );
  await tester.ensureVisible(picker);
  await tester.tap(picker);
  await tester.pumpAndSettle();
  expect(find.byType(Dialog), findsOneWidget);
  expect(find.text('22:00 – 06:00 (+1 day)'), findsOneWidget);
  await tester.tap(find.text('Night shift'));
  await tester.pumpAndSettle();
}

Future<void> _finishResult(WidgetTester tester, String title) async {
  final content = tester.widget<AppResultContent>(
    find.byType(AppResultContent),
  );
  expect(content.title, title);
  expect(content.status, AppResultStatus.success);
  await tester.tap(find.widgetWithText(AppButton, 'Done'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'shift filters support multiple selections independently on both tabs',
    (tester) async {
      final client = await _openWorkspace(tester);
      final shiftChip = find.widgetWithText(RequestFilterChip, 'Shift');
      final selectedChip = find.widgetWithText(RequestFilterChip, 'Shift · 2');
      final night = find.widgetWithText(CheckboxListTile, 'Night shift');
      final previous = find.widgetWithText(CheckboxListTile, 'Previous shift');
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
      const approvalEndpoint = '$flexHourEndpoint/approval/pending';

      await openPicker(shiftChip);
      expect(find.text('22:00 – 06:00 (+1 day)'), findsOneWidget);
      expect(find.text('08:00 – 17:00'), findsOneWidget);
      expect(client.calls.last.values, isNot(contains('showInRequest')));
      await tester.tap(night);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppButton, 'Apply (1)'), findsOneWidget);
      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(latestList(flexHourEndpoint)['shift.id'], isNull);
      await tester.tap(find.widgetWithText(AppButton, 'Apply (2)'));
      await tester.pumpAndSettle();
      expect(latestList(flexHourEndpoint)['shift.id'], [4, 5]);
      await openPicker(selectedChip);
      expect(tester.widget<CheckboxListTile>(night).value, isTrue);
      expect(tester.widget<CheckboxListTile>(previous).value, isTrue);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Approvals'));
      await tester.pumpAndSettle();
      await openPicker(shiftChip);
      expect(tester.widget<CheckboxListTile>(night).value, isFalse);
      await tester.tap(night);
      await tester.pumpAndSettle();
      await tester.tap(previous);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Apply (2)'));
      await tester.pumpAndSettle();
      expect(latestList(approvalEndpoint)['shift.id'], [4, 5]);
      await openPicker(selectedChip);
      await tester.tap(find.widgetWithText(AppButton, 'Clear'));
      await tester.pumpAndSettle();
      expect(latestList(approvalEndpoint), isNot(contains('shift.id')));
      expect(latestList(flexHourEndpoint)['shift.id'], [4, 5]);
      expect(
        client.calls.where((call) => call.values['size'] == 1),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'new route creates Flex Hour using range and versioned shift picker',
    (tester) async {
      final client = await _openWorkspace(tester);
      await tester.tap(find.text('New Flexi Time'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppPickerFormField<DateTimeRange>>(
              find.byType(AppPickerFormField<DateTimeRange>),
            )
            .label,
        'Effective period',
      );
      expect(find.text('Duration'), findsNothing);
      expect(find.text('Working location'), findsNothing);
      expect(find.text('Save draft'), findsNothing);
      final submit = find.widgetWithText(AppButton, 'Submit');
      expect(tester.widget<AppButton>(submit).onPressed, isNull);
      await tester.tap(
        find.descendant(
          of: find.byType(AppPickerFormField<DateTimeRange>),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('3'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await _pickShift(tester);
      final shiftLookup = client.calls.lastWhere(
        (call) => call.path.endsWith('/api/v1/shift'),
      );
      expect(shiftLookup.values['showInRequest'], isTrue);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(client.calls.where((call) => call.method == 'POST'), isEmpty);
      final approver = find.byWidgetPredicate(
        (widget) =>
            widget is AppPickerFormField<EmployeeIdentity> &&
            widget.label == 'Manager',
      );
      await tester.ensureVisible(approver);
      await tester.tap(
        find.descendant(of: approver, matching: find.byType(InkWell)),
      );
      await tester.pumpAndSettle();
      final ownerLookup = client.calls.lastWhere(
        (call) => call.path.endsWith('/api/v1/employee'),
      );
      expect(ownerLookup.values, containsPair('recordRule', 0));
      expect(ownerLookup.values, containsPair('id', [8]));
      await tester.tap(find.text('Reviewer'));
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      final save = client.calls.singleWhere((call) => call.method == 'POST');
      expect((save.values['workflow_executors'] as List).single, {
        'node': {'id': 51, 'version': 3},
        'executor': {'id': 8, 'name': 'Reviewer', 'code': 'E008', 'version': 5},
      });
      expect(save.path, endsWith(flexHourEndpoint));
      expect(save.values['workflow_status'], 'SUBMITTED');
      expect(save.values['effective_date'], isA<String>());
      expect(save.values['effective_date'], save.values['expiry_date']);
      expect(save.values['shift'], {
        'id': 4,
        'name': 'Night shift',
        'version': 9,
      });
      expect(save.values.containsKey('duration'), isFalse);
      await _finishResult(tester, 'Submitted');
      expect(find.text('New Flexi Time'), findsOneWidget);
    },
  );

  testWidgets(
    'summary and view details fetch fresh Flex Hour and edit saves version',
    (tester) async {
      final client = await _openWorkspace(tester);
      int detailLoads() => client.calls
          .where(
            (call) =>
                call.method == 'GET' &&
                call.path.endsWith('$flexHourEndpoint/11'),
          )
          .length;
      expect(find.text('Summary shift · 08:00 – 17:00'), findsOneWidget);
      await tester.tap(find.text('FH-0011'));
      await tester.pumpAndSettle();
      expect(detailLoads(), 1);
      expect(find.text('Fresh shift · 22:00 – 06:00 (+1 day)'), findsOneWidget);
      expect(find.text('Reviewer'), findsOneWidget);
      await tester.tap(find.text('View details'));
      await tester.pumpAndSettle();
      expect(detailLoads(), 2);
      expect(find.text('Fresh shift · 22:00 – 06:00 (+1 day)'), findsOneWidget);
      expect(find.byType(AppPickerFormField<RequestReference>), findsNothing);
      expect(find.text('Approval flow'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Cancel request'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      // Detail closes the preview; reopen to edit the fresh record.
      if (find.byTooltip('Edit Flexi Time').evaluate().isEmpty) {
        await tester.tap(find.text('FH-0011'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('Edit Flexi Time'));
      await tester.pumpAndSettle();
      expect(find.text('Fresh shift'), findsOneWidget);
      await _pickShift(tester);
      final submit = find.widgetWithText(AppButton, 'Submit');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      final save = client.calls.singleWhere((call) => call.method == 'PUT');
      expect(save.path, endsWith('$flexHourEndpoint/11'));
      expect(save.values['version'], 4);
      expect(save.values['shift'], {
        'id': 4,
        'name': 'Night shift',
        'version': 9,
      });
      await _finishResult(tester, 'Submitted');
    },
  );

  testWidgets(
    'approval preview executes approve directly using Flex Hour workflow',
    (tester) async {
      final client = await _openWorkspace(tester);
      await tester.tap(find.text('Approvals'));
      await tester.pumpAndSettle();
      expect(
        find.text('Night schedule · 22:00 – 06:00 (+1 day)'),
        findsOneWidget,
      );
      await tester.tap(find.text('FH-0012'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppSummaryFields),
          matching: find.text('Night schedule · 22:00 – 06:00 (+1 day)'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(OutlinedButton, 'Approve'));
      await tester.pumpAndSettle();
      final command = client.calls.singleWhere((call) => call.method == 'POST');
      expect(command.path, endsWith('$flexHourEndpoint/approval'));
      expect(command.values['workflow_status'], 'APPROVED');
      expect(command.values['workflow'], flexHourJson()['workflow']);
      expect(command.values['remark'], isEmpty);
      await _finishResult(tester, 'Approved');
    },
  );
}
