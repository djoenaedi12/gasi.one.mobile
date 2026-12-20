import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/data/models/attendance_correction_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/data/repositories/attendance_correction_repository_impl.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/domain/entities/attendance_correction.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/domain/entities/attendance_correction_draft.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/domain/entities/attendance_correction_type.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/domain/entities/attendance_correction_type_filter.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/presentation/cubits/attendance_correction_form_cubit.dart';

import '../../support/attendance_test_api.dart';
import 'attendance_correction_fixture.dart';

void main() {
  late AttendanceTestApi client;
  late AttendanceCorrectionRepositoryImpl repository;
  Object? response;

  setUp(() {
    client = AttendanceTestApi(respond: (_) => response);
    repository = AttendanceCorrectionRepositoryImpl(
      RequestApi(
        client: client,
        context: AttendanceTestContext(),
        headers: () => {},
      ),
    );
  });
  tearDown(() => client.close());

  test('decodes a correction spanning midnight and encodes existing entity versions', () async {
    final request = AttendanceCorrectionModel.decode(correctionJson());
    expect(request.attendanceDate, DateTime(2026, 12, 7));
    expect(request.type, AttendanceCorrectionType.both);
    expect(request.checkIn, DateTime(2026, 12, 7, 22));
    expect(request.checkOut, DateTime(2026, 12, 8, 6));
    expect(request.attachments.single.name, 'evidence.pdf');
    expect(request.canEdit, isTrue);
    final draft = AttendanceCorrectionDraft.fromRequest(request);
    response = correctionJson();
    expect(
      await repository.update(11, draft, action: WorkflowAction.submit),
      isA<Success<AttendanceCorrection>>(),
    );
    expect(client.calls.last.path, endsWith('$correctionEndpoint/11'));
    final payload = client.calls.last.values;
    expect(payload['attendance_date'], '2026-12-07');
    expect(payload['correction_type'], 'BOTH');
    expect(payload['check_in'], '2026-12-07 22:00:00');
    expect(payload['check_out'], '2026-12-08 06:00:00');
    expect(payload['version'], 4);
    expect(payload['workflow'], correctionJson()['workflow']);
    expect(payload['medias'], correctionJson()['medias']);
    expect(payload['employee'], {
      'id': 7,
      'name': 'Employee',
      'code': 'E007',
      'version': 2,
    });
    expect(
      (payload['custom_values'] as List).single,
      containsPair('customized_type', 'AttendanceCorrection'),
    );
    expect(payload, isNot(contains('date_from')));
    expect(payload, isNot(contains('date_to')));
    await repository.cancel(request);
    expect(client.calls.last.values['workflow_status'], 'CANCELLED');
    expect(client.calls.last.values['workflow'], correctionJson()['workflow']);
    expect(client.calls.last.values['check_out'], '2026-12-08 06:00:00');
  });

  test('uses attendance date filters and approval routes', () async {
    response = attendanceTestPage([correctionJson()]);
    await repository.list(
      RequestQuery(
        filters: const {
          'statusFilter': ['PENDING'],
          'periodFrom': '2026-12-01',
          'periodTo': '2026-12-31',
        },
      ),
    );
    expect(client.calls.last.path, endsWith(correctionEndpoint));
    expect(client.calls.last.values['attendanceDate.gte'], '2026-12-01');
    expect(client.calls.last.values['attendanceDate.lte'], '2026-12-31');
    expect(client.calls.last.values, isNot(contains('employee')));
    await repository.list(
      RequestQuery(
        mode: RequestMode.approval,
        filters: const {
          'approvalStatusFilter': ['PENDING'],
          RequestEmployeeFilter.selectionKey: [
            RequestReference(id: 8, label: 'Manager'),
            RequestReference(id: 9, label: 'Employee 9'),
          ],
        },
      ),
    );
    expect(
      client.calls.last.path,
      endsWith('$correctionEndpoint/approval/pending'),
    );
    expect(client.calls.last.values['employee.id'], [8, 9]);
    await repository.list(
      RequestQuery(
        mode: RequestMode.approval,
        filters: const {
          'approvalStatusFilter': ['APPROVED'],
        },
      ),
    );
    expect(
      client.calls.last.path,
      endsWith('$correctionEndpoint/approval/history'),
    );
    expect(client.calls.last.values['executedWorkflowStatus'], ['APPROVED']);
  });

  test(
    'maps correction type filters to enum values on both request modes',
    () async {
      response = attendanceTestPage([]);
      for (final (mode, status, endpoint) in [
        (RequestMode.submission, 'PENDING', correctionEndpoint),
        (
          RequestMode.approval,
          'PENDING',
          '$correctionEndpoint/approval/pending',
        ),
        (
          RequestMode.approval,
          'APPROVED',
          '$correctionEndpoint/approval/history',
        ),
      ]) {
        for (final selected in [
          ['CHECK_IN', 'CHECK_OUT'],
          ['BOTH'],
          <String>[],
        ]) {
          final result = await repository.list(
            RequestQuery(
              mode: mode,
              filters: {
                if (mode == RequestMode.submission)
                  'statusFilter': [status]
                else
                  'approvalStatusFilter': [status],
                AttendanceCorrectionTypeFilter.selectionKey: selected,
                'periodFrom': '2026-12-01',
              },
            ),
          );
          expect(result, isA<Success<PageResult<AttendanceCorrection>>>());
          final call = client.calls.last;
          expect(call.path, endsWith(endpoint));
          expect(
            call.values['correctionType.in'],
            selected.isEmpty ? isNull : selected,
          );
          expect(
            call.values,
            isNot(contains(AttendanceCorrectionTypeFilter.selectionKey)),
          );
          expect(call.values['attendanceDate.gte'], '2026-12-01');
        }
      }
    },
  );

  test(
    'uses AttendanceCorrection custom fields and workflow route type',
    () async {
      response = attendanceTestPage([]);
      expect(
        await repository.customFields(),
        isA<Success<List<CustomFieldDefinition>>>(),
      );
      expect(client.calls.last.values['type'], 'AttendanceCorrection');
      response = [
        {'id': 51, 'name': 'Manager', 'editable': true},
      ];
      await repository.overrideExecutors(7);
      expect(client.calls.last.values['routeType'], 'ATTENDANCE_CORRECTION');
      response = [
        {'nodeId': 51, 'nodeName': 'Manager', 'status': 'Waiting'},
      ];
      expect(
        await repository.approvalFlow(11),
        isA<Success<List<WorkflowApprovalNode>>>(),
      );
      expect(
        client.calls.last.path,
        endsWith('$correctionEndpoint/approval/happy/flow/11'),
      );
      response = [
        {
          'id': 31,
          'seq_number': 1,
          'node': {'node_type': 'APPLICANT'},
        },
      ];
      expect(
        (await repository.applicantSendBackTarget(21) as Success<int?>).data,
        31,
      );
      response = correctionJson();
      await repository.execute(
        const WorkflowCommand(
          action: WorkflowAction.reject,
          workflowId: 21,
          remark: 'Correction needed',
        ),
      );
      expect(client.calls.last.path, endsWith('$correctionEndpoint/approval'));
      expect(client.calls.last.values['remark'], 'Correction needed');
      expect(
        client.calls.last.values['workflow'],
        correctionJson()['workflow'],
      );
    },
  );

  test('form rejects check-out before check-in and saves valid dates crossing midnight', () async {
    final context = AttendanceTestContext();
    final transport = AttendanceTestApi(
      respond: (call) {
        if (call.path.endsWith('/customfield')) return attendanceTestPage([]);
        if (call.path.endsWith('/getoverridenode')) return [];
        return correctionJson(status: 'DRAFTED');
      },
    );
    addTearDown(transport.close);
    final repo = AttendanceCorrectionRepositoryImpl(
      RequestApi(client: transport, context: context, headers: () => {}),
    );
    final cubit = AttendanceCorrectionFormCubit(
      repository: repo,
      contextProvider: context,
    );
    addTearDown(cubit.close);
    await cubit.prepare();
    expect(cubit.hasUnsavedChanges, isFalse);
    final date = DateTime(2026, 12, 7);
    final checkIn = DateTime(2026, 12, 7, 22);
    cubit.setValues((
      type: AttendanceCorrectionType.both,
      attendanceDate: date,
      checkIn: checkIn,
      checkOut: DateTime(2026, 12, 7, 6),
    ));
    expect(cubit.canSave, isFalse);
    expect(
      await cubit.save(action: WorkflowAction.submit, description: ''),
      isA<FailureResult<void>>(),
    );
    cubit.setValues((
      type: AttendanceCorrectionType.both,
      attendanceDate: date,
      checkIn: checkIn,
      checkOut: DateTime(2026, 12, 8, 6),
    ));
    expect(cubit.canSave, isTrue);
    expect(cubit.hasUnsavedChanges, isTrue);
    for (final action in [WorkflowAction.submit, WorkflowAction.draft]) {
      expect(
        await cubit.save(action: action, description: '   '),
        isA<FailureResult<void>>(),
      );
    }
    expect(transport.calls.where((call) => call.method == 'POST'), isEmpty);
    expect(
      await cubit.save(
        action: WorkflowAction.draft,
        description: 'Missed check-out',
      ),
      isA<Success<void>>(),
    );
    final save = transport.calls.singleWhere((call) => call.method == 'POST');
    expect(save.path, endsWith(correctionEndpoint));
    expect(save.values['workflow_status'], 'DRAFTED');
    expect(save.values['check_out'], '2026-12-08 06:00:00');
  });

  test('validates and encodes each correction type independently', () async {
    final context = AttendanceTestContext();
    final transport = AttendanceTestApi(
      respond: (call) {
        if (call.path.endsWith('/customfield')) return attendanceTestPage([]);
        if (call.path.endsWith('/getoverridenode')) return [];
        return correctionJson(
          correctionType: call.values['correction_type'] as String?,
          checkIn: call.values['check_in'] as String?,
          checkOut: call.values['check_out'] as String?,
        );
      },
    );
    addTearDown(transport.close);
    final repo = AttendanceCorrectionRepositoryImpl(
      RequestApi(client: transport, context: context, headers: () => {}),
    );
    final cubit = AttendanceCorrectionFormCubit(
      repository: repo,
      contextProvider: context,
    );
    addTearDown(cubit.close);
    await cubit.prepare();
    final date = DateTime(2026, 12, 7);
    final checkIn = DateTime(2026, 12, 7, 22);
    final checkOut = DateTime(2026, 12, 8, 6);
    for (final type in AttendanceCorrectionType.values) {
      cubit.setValues((
        type: type,
        attendanceDate: date,
        checkIn: null,
        checkOut: null,
      ));
      expect(cubit.canSave, isFalse);
      cubit.setValues((
        type: type,
        attendanceDate: date,
        checkIn: type.includesCheckIn ? checkIn : null,
        checkOut: type.includesCheckOut ? checkOut : null,
      ));
      expect(cubit.canSave, isTrue);
      expect(
        await cubit.save(
          action: WorkflowAction.submit,
          description: 'Correction',
        ),
        isA<Success<void>>(),
      );
      final payload = transport.calls.last.values;
      expect(payload['correction_type'], type.wireValue);
      expect(
        payload['check_in'],
        type.includesCheckIn ? '2026-12-07 22:00:00' : null,
      );
      expect(
        payload['check_out'],
        type.includesCheckOut ? '2026-12-08 06:00:00' : null,
      );
    }
    // Switching from both to a single type retains the local selection, but
    // the inactive timestamp must never be submitted.
    cubit.setValues((
      type: AttendanceCorrectionType.checkIn,
      attendanceDate: date,
      checkIn: checkIn,
      checkOut: checkOut,
    ));
    expect(
      await cubit.save(action: WorkflowAction.draft, description: 'Correction'),
      isA<Success<void>>(),
    );
    expect(transport.calls.last.values['check_out'], isNull);
    final request = AttendanceCorrectionModel.decode(
      correctionJson(correctionType: 'CHECK_OUT', checkIn: null),
    );
    expect(request.type, AttendanceCorrectionType.checkOut);
    expect(request.checkIn, isNull);
    expect(
      AttendanceCorrectionModel.encodeCancellation(request)['correction_type'],
      'CHECK_OUT',
    );
  });
}
