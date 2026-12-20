import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_time_attendance/src/features/flex_hour/data/models/flex_hour_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/flex_hour/data/repositories/flex_hour_repository_impl.dart';
import 'package:gasione_plugin_time_attendance/src/features/flex_hour/domain/entities/flex_hour.dart';
import 'package:gasione_plugin_time_attendance/src/features/flex_hour/domain/entities/flex_hour_draft.dart';
import 'package:gasione_plugin_time_attendance/src/features/flex_hour/domain/entities/flex_hour_shift_filter.dart';

import '../../support/attendance_test_api.dart';
import 'flex_hour_fixture.dart';

void main() {
  test('decodes effective dates, shift version and common workflow data', () {
    final request = FlexHourModel.decode(flexHourJson(status: 'SENDBACKED'));
    expect(request.dateFrom, DateTime(2026, 12, 7));
    expect(request.dateTo, DateTime(2026, 12, 8));
    expect(request.shift?.id, 3);
    expect(request.shift?.version, 6);
    expect(request.shift?.subtitle, '08:00 – 17:00');
    expect(
      FlexHourModel.decode(flexHourJson(crossDay: true)).shift?.subtitle,
      '22:00 – 06:00 (+1 day)',
    );
    expect(request.attachments.map((item) => item.name), [
      'evidence.pdf',
      'legacy.pdf',
    ]);
    expect(request.customFieldLabels, {5: 'Category'});
    expect(request.canEdit, isTrue);
    expect(request.executors.single.employee?.name, 'Manager');
  });

  late AttendanceTestApi client;
  late FlexHourRepositoryImpl repository;
  late RequestApi api;
  Object? response;

  setUp(() {
    client = AttendanceTestApi(respond: (_) => response);
    api = RequestApi(
      client: client,
      context: AttendanceTestContext(),
      headers: () => {},
    );
    repository = FlexHourRepositoryImpl(api);
  });

  tearDown(() => client.close());

  test('uses Flex Hour date filters and approval endpoints', () async {
    response = attendanceTestPage([flexHourJson()]);
    final result = await repository.list(
      RequestQuery(
        filters: {
          'statusFilter': ['PENDING'],
          'periodFrom': '2026-12-01',
          'periodTo': '2026-12-31',
        },
      ),
    );
    expect(result, isA<Success<PageResult<FlexHour>>>());
    final call = client.calls.last;
    expect(call.path, endsWith(flexHourEndpoint));
    expect(call.values['workflowStatus.in'], [
      'SUBMITTED',
      'APPROVAL_PROCESS',
      'SENDBACKED',
    ]);
    expect(call.values['effectiveDate.gte'], '2026-12-01');
    expect(call.values['expiryDate.lte'], '2026-12-31');
    expect(call.values.containsKey('employee'), isFalse);

    await repository.list(
      RequestQuery(
        mode: RequestMode.approval,
        filters: {
          'approvalStatusFilter': ['PENDING'],
          RequestEmployeeFilter.selectionKey: const [
            RequestReference(id: 9, label: 'Employee 9'),
            RequestReference(id: 10, label: 'Employee 10'),
          ],
        },
      ),
    );
    expect(
      client.calls.last.path,
      endsWith('$flexHourEndpoint/approval/pending'),
    );
    expect(client.calls.last.values['employee.id'], [9, 10]);
    expect(client.calls.last.values['executor'], 7);

    await repository.list(
      RequestQuery(
        mode: RequestMode.approval,
        filters: {
          'approvalStatusFilter': ['APPROVED'],
        },
      ),
    );
    expect(
      client.calls.last.path,
      endsWith('$flexHourEndpoint/approval/history'),
    );
    expect(client.calls.last.values['executedWorkflowStatus'], ['APPROVED']);
  });

  test(
    'shift filters encode IDs on submission and both approval endpoints',
    () async {
      response = attendanceTestPage([]);
      const day = RequestReference(id: 3, label: 'Day shift');
      const night = RequestReference(id: 4, label: 'Night shift');
      for (final (mode, status, endpoint) in [
        (RequestMode.submission, 'PENDING', flexHourEndpoint),
        (RequestMode.approval, 'PENDING', '$flexHourEndpoint/approval/pending'),
        (
          RequestMode.approval,
          'APPROVED',
          '$flexHourEndpoint/approval/history',
        ),
      ]) {
        for (final shifts in [
          [day, night],
          [night],
          <RequestReference>[],
        ]) {
          final result = await repository.list(
            RequestQuery(
              mode: mode,
              filters: {
                if (mode == RequestMode.submission)
                  'statusFilter': [status]
                else
                  'approvalStatusFilter': [status],
                'periodFrom': '2026-12-01',
                if (mode == RequestMode.approval) 'employeeFilterId': 42,
                FlexHourShiftFilter.selectionKey: shifts,
              },
            ),
          );
          expect(result, isA<Success<PageResult<FlexHour>>>());
          final call = client.calls.last;
          expect(call.path, endsWith(endpoint));
          expect(
            call.values['shift.id'],
            shifts.isEmpty ? isNull : shifts.map((shift) => shift.id).toList(),
          );
          expect(
            call.values,
            isNot(contains(FlexHourShiftFilter.selectionKey)),
          );
          expect(call.values['effectiveDate.gte'], '2026-12-01');
          if (mode == RequestMode.approval) {
            expect(call.values['employee.id'], [42]);
          }
        }
      }
    },
  );

  test(
    'submits, edits and cancels Flex Hour with its own wire fields',
    () async {
      final request = FlexHourModel.decode(flexHourJson());
      final draft = FlexHourDraft.fromRequest(request);
      response = flexHourJson();
      expect(
        await repository.create(draft, action: WorkflowAction.submit),
        isA<Success<FlexHour>>(),
      );
      final payload = client.calls.last.values;
      expect(client.calls.last.path, endsWith(flexHourEndpoint));
      expect(payload['workflow_status'], 'SUBMITTED');
      expect(payload['effective_date'], '2026-12-07');
      expect(payload['expiry_date'], '2026-12-08');
      expect(payload['shift'], {'id': 3, 'name': 'Day shift', 'version': 6});
      expect(payload['employee'], {
        'id': 7,
        'name': 'Employee',
        'code': 'E007',
        'version': 2,
      });
      expect(
        (payload['custom_values'] as List).single,
        containsPair('customized_type', 'FlexHour'),
      );
      expect(payload.containsKey('duration'), isFalse);
      expect(payload.containsKey('working_location'), isFalse);

      await repository.update(11, draft, action: WorkflowAction.draft);
      expect(client.calls.last.method, 'PUT');
      expect(client.calls.last.path, endsWith('$flexHourEndpoint/11'));
      expect(client.calls.last.values['workflow_status'], 'DRAFTED');
      expect(client.calls.last.values['version'], 4);
      expect(client.calls.last.values['workflow'], flexHourJson()['workflow']);
      expect(client.calls.last.values['medias'], flexHourJson()['medias']);

      expect(await repository.cancel(request), isA<Success<void>>());
      expect(client.calls.last.values['workflow_status'], 'CANCELLED');
      expect(client.calls.last.values['workflow'], flexHourJson()['workflow']);
    },
  );

  test(
    'uses FlexHour custom fields, FLEX_HOUR override nodes and happy flow',
    () async {
      response = attendanceTestPage([]);
      expect(
        await repository.customFields(),
        isA<Success<List<CustomFieldDefinition>>>(),
      );
      expect(client.calls.last.values['type'], 'FlexHour');
      response = [
        {'id': 51, 'name': 'Manager', 'editable': true},
      ];
      final nodes = await repository.overrideExecutors(7);
      expect(nodes, isA<Success>());
      expect(client.calls.last.values['routeType'], 'FLEX_HOUR');

      response = [
        {
          'nodeId': 51,
          'nodeName': 'Manager',
          'ownerName': 'Approver',
          'ownerCount': 1,
          'status': 'Waiting',
        },
      ];
      final flow = await repository.approvalFlow(11);
      expect(flow, isA<Success<List<WorkflowApprovalNode>>>());
      expect(
        client.calls.last.path,
        endsWith('$flexHourEndpoint/approval/happy/flow/11'),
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
      expect(
        client.calls.last.path,
        endsWith('$flexHourEndpoint/send-back/21'),
      );

      response = flexHourJson();
      await repository.execute(
        const WorkflowCommand(
          action: WorkflowAction.reject,
          workflowId: 21,
          remark: 'Revision',
        ),
      );
      expect(client.calls.last.path, endsWith('$flexHourEndpoint/approval'));
      expect(client.calls.last.values['workflow_status'], 'REJECTED');
      expect(client.calls.last.values['workflow'], flexHourJson()['workflow']);
    },
  );

  test('loads requestable shifts through installed shift collection', () async {
    response = attendanceTestPage([
      {'id': 3, 'name': 'Day shift', 'version': 6, 'show_in_request': true},
    ]);
    final result = await ApiRequestReferenceRepository(api)
        .list(RequestReferenceKind.shift, search: 'Day');
    final call = client.calls.last;
    expect(call.path, endsWith('/api/v1/shift'));
    expect(call.values['showInRequest'], true);
    expect(call.values['name.like'], 'Day');
    final shift =
        (result as Success<PageResult<RequestReference>>).data.content.single;
    expect(shift.version, 6);
    expect(shift.eligible, isTrue);

    response = attendanceTestPage([
      {
        'id': 4,
        'name': 'Previous shift',
        'version': 7,
        'show_in_request': false,
      },
    ]);
    final references = ApiRequestReferenceRepository(api);
    final allShifts = await references.list(
      RequestReferenceKind.shift,
      filters: const {'showInRequest': null},
    );
    expect(client.calls.last.values, isNot(contains('showInRequest')));
    expect(
      (allShifts as Success<PageResult<RequestReference>>)
          .data
          .content
          .single
          .eligible,
      isTrue,
    );
    final requestable = await references.list(RequestReferenceKind.shift);
    expect(client.calls.last.values['showInRequest'], isTrue);
    expect(
      (requestable as Success<PageResult<RequestReference>>)
          .data
          .content
          .single
          .eligible,
      isFalse,
    );
  });
}
