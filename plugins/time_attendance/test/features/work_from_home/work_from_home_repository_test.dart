import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/data/models/work_from_home_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/data/repositories/work_from_home_repository_impl.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/entities/work_from_home.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/entities/work_from_home_draft.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/entities/work_from_home_location_filter.dart';

import 'work_from_home_model_test.dart';

final class _Context implements BusinessContextProvider {
  @override
  ActiveBusinessContext? get activeContext => ActiveBusinessContext(
    company: const CompanyIdentity(
      code: 'ACME',
      baseUrl: 'https://tenant.test/epc',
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

final class _ApiClient extends ApiClient {
  _ApiClient() : super(enableLogging: false, enableRetry: false);

  Object? response;
  final calls = <({String method, String path, Map<String, Object?> values})>[];

  Future<Map<String, dynamic>> _result(
    String method,
    String path,
    Map<String, Object?> values,
  ) async {
    calls.add((method: method, path: path, values: values));
    return {'success': true, 'data': response};
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    bool authenticated = true,
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
  }) => _result('GET', path, queryParameters ?? {});

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, Object?>? data,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    bool authenticated = true,
  }) => _result('POST', path, data ?? {});

  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, Object?>? data,
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    bool authenticated = true,
    int? sessionVersion,
  }) => _result('PUT', path, data ?? {});
}

void main() {
  late _ApiClient client;
  late WorkFromHomeRepositoryImpl repository;

  setUp(() {
    client = _ApiClient();
    final context = _Context();
    repository = WorkFromHomeRepositoryImpl(
      RequestApi(client: client, context: context, headers: () => {}),
    );
  });

  tearDown(() => client.close());

  test('happy flow uses the WFH request id and preserves node order', () async {
    client.response = [
      {
        'nodeId': 41,
        'nodeName': 'Applicant',
        'ownerName': 'Employee',
        'ownerCount': 1,
        'ownerType': 'APPLICANT',
        'status': 'Submitted',
      },
      {
        'nodeid': 51,
        'nodename': 'Manager',
        'ownername': 'Reviewer',
        'ownercount': 3,
        'ownertype': 'EMPLOYEE',
        'status': 'Pending Approval',
      },
    ];
    final result = await repository.approvalFlow(11);

    expect(client.calls.single.method, 'GET');
    expect(
      client.calls.single.path,
      endsWith('/api/v1/attendance/wfh/approval/happy/flow/11'),
    );
    final nodes = (result as Success<List<WorkflowApprovalNode>>).data;
    expect(nodes.map((node) => node.id), [41, 51]);
    expect(nodes.last.ownerName, 'Reviewer');
    expect(nodes.last.ownerCount, 3);
    expect(nodes.last.status, 'Pending Approval');
  });

  test('approval owners use the workflow id, node id and pagination', () async {
    client.response = {
      'content': [
        {'id': 9, 'name': 'Reviewer', 'code': 'E009'},
      ],
      'number': 1,
      'size': 10,
      'total_elements': 11,
      'total_pages': 2,
    };
    final result = await repository.approvalOwners(
      workflowId: 21,
      nodeId: 51,
      page: 1,
      size: 10,
    );
    final call = client.calls.single;
    expect(call.method, 'GET');
    expect(
      call.path,
      endsWith('/api/v1/workflow/node/owner/getowner-employee'),
    );
    expect(call.values, {'workflow': 21, 'node': 51, 'page': 1, 'size': 10});
    final owners = (result as Success<PageResult<EmployeeIdentity>>).data;
    expect(owners.content.single.number, 'E009');
    expect(owners.hasNext, isFalse);
  });

  test('send back targets the latest eligible applicant activity', () async {
    final approver = {
      'id': 47,
      'seq_number': 4,
      'node': {'node_type': 'APPROVER'},
    };
    client.response = [
      approver,
      {
        'id': 33,
        'seq_number': 3,
        'node': {'node_type': 'APPLICANT'},
      },
      {
        'id': 31,
        'seq_number': 1,
        'node': {'node_type': 'APPLICANT'},
      },
    ];

    final result = await repository.applicantSendBackTarget(21);

    expect(client.calls.single.method, 'GET');
    expect(
      client.calls.single.path,
      endsWith('/api/v1/attendance/wfh/send-back/21'),
    );
    expect((result as Success<int?>).data, 33);

    client.response = [approver];
    final missingApplicant = await repository.applicantSendBackTarget(21);
    expect((missingApplicant as Success<int?>).data, isNull);
  });

  test('cancellation updates the existing request with CANCELLED', () async {
    final request = WorkFromHomeModel.decode(
      workFromHomeJson(status: 'PULLBACKED'),
    );
    final result = await repository.cancel(request);

    expect(result, isA<Success<void>>());
    final call = client.calls.single;
    expect(call.method, 'PUT');
    expect(call.path, endsWith('/api/v1/attendance/wfh/11'));
    expect(call.values, containsPair('workflow_status', 'CANCELLED'));
    expect(call.values, containsPair('version', 4));
    expect(call.values, containsPair('description', 'Focus work'));
    expect(call.values, containsPair('attachment', 'legacy.pdf'));
    expect(call.values['workflow'], request.workflowReference);
  });

  test(
    'editing a draft retains the workflow entity for either save action',
    () async {
      final record = workFromHomeJson(status: 'DRAFTED');
      client.response = record;
      final request = (await repository.find(11) as Success<WorkFromHome>).data;

      for (final action in [WorkflowAction.draft, WorkflowAction.submit]) {
        final result = await repository.update(
          11,
          WorkFromHomeDraft.fromRequest(request),
          action: action,
        );
        expect(result, isA<Success<WorkFromHome>>());
        final call = client.calls.last;
        expect(call.method, 'PUT');
        expect(call.path, endsWith('/api/v1/attendance/wfh/11'));
        expect(call.values['workflow'], record['workflow']);
        expect((call.values['workflow'] as Map)['version'], 0);
      }
    },
  );

  test('submission list encodes search, status and period filters', () async {
    client.response = {
      'content': [workFromHomeJson(status: 'DRAFTED')],
      'number': 0,
      'size': 10,
      'total_elements': 1,
      'total_pages': 1,
    };

    await repository.list(
      RequestQuery(
        search: 'WFH-0011',
        filters: const {
          'statusFilter': ['PENDING', 'APPROVED', 'DRAFTED', 'PULLBACKED'],
          'periodFrom': '2026-06-01',
          'periodTo': '2026-06-30',
        },
      ),
    );

    expect(client.calls.single.path, endsWith('/api/v1/attendance/wfh'));
    expect(client.calls.single.values, isNot(contains('employee')));
    expect(
      client.calls.single.values,
      containsPair('requestNo.like', 'WFH-0011'),
    );
    expect(
      client.calls.single.values,
      containsPair('workflowStatus.in', [
        'SUBMITTED',
        'APPROVAL_PROCESS',
        'SENDBACKED',
        'APPROVED',
        'DRAFTED',
        'PULLBACKED',
      ]),
    );
    expect(
      client.calls.single.values,
      containsPair('dateFrom.gte', '2026-06-01'),
    );
    expect(
      client.calls.single.values,
      containsPair('dateTo.lte', '2026-06-30'),
    );
  });

  test('submission sends employee only when explicitly filtered', () async {
    client.response = {
      'content': [],
      'number': 0,
      'size': 10,
      'total_elements': 0,
      'total_pages': 0,
    };
    await repository.list(RequestQuery());
    expect(client.calls.single.values, isNot(contains('employee')));
    expect(client.calls.single.values, isNot(contains('workflowStatus.in')));

    await repository.list(
      RequestQuery(filters: const {'employeeFilterId': 42}),
    );
    expect(client.calls.last.values, containsPair('employee', 42));
    expect(client.calls.last.values, isNot(contains('employeeFilterId')));
  });

  test('approval list and duration use installed endpoints', () async {
    client.response = {
      'content': [workFromHomeJson(status: 'SUBMITTED')],
      'number': 0,
      'size': 10,
      'total_elements': 1,
      'total_pages': 1,
    };
    await repository.list(
      RequestQuery(
        mode: RequestMode.approval,
        filters: const {
          'approvalStatusFilter': ['PENDING'],
          'employeeFilterId': 42,
        },
      ),
    );
    expect(client.calls.last.path, endsWith('/approval/pending'));
    expect(client.calls.last.values, containsPair('executor', 7));
    expect(client.calls.last.values, containsPair('employee.id', [42]));
    expect(client.calls.last.values, isNot(contains('employee')));
    expect(client.calls.last.values, isNot(contains('executedWorkflowStatus')));

    await repository.list(
      RequestQuery(
        mode: RequestMode.approval,
        filters: const {
          'approvalStatusFilter': ['APPROVED'],
        },
      ),
    );
    expect(client.calls.last.path, endsWith('/approval/history'));
    expect(
      client.calls.last.values,
      containsPair('executedWorkflowStatus', ['APPROVED']),
    );
    expect(client.calls.last.values, isNot(contains('approvalStatusFilter')));

    client.response = 2.5;
    final duration = await repository.calculateDuration(
      employeeId: 7,
      dateFrom: DateTime(2026, 12, 7),
      dateTo: DateTime(2026, 12, 9),
    );
    expect((duration as Success<double>).data, 2.5);
    expect(client.calls.last.path, endsWith('/duration'));
    expect(client.calls.last.values['dateFrom'], '2026-12-07');
  });

  test('approval encodes employee IDs as repeated URL parameters', () async {
    final urls = <Uri>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            urls.add(options.uri);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'data': {
                    'content': [],
                    'number': 0,
                    'size': 10,
                    'total_elements': 0,
                    'total_pages': 0,
                  },
                },
              ),
            );
          },
        ),
      );
    final transport = ApiClient(dio: dio, enableRetry: false);
    addTearDown(transport.close);
    final service = WorkFromHomeRepositoryImpl(
      RequestApi(client: transport, context: _Context(), headers: () => {}),
    );
    const first = RequestReference(id: 42, label: 'First employee');
    const second = RequestReference(id: 89, label: 'Second employee');

    for (final (status, endpoint, employees) in [
      ('PENDING', 'pending', [first]),
      ('APPROVED', 'history', [first, second]),
      ('PENDING', 'pending', <RequestReference>[]),
    ]) {
      final result = await service.list(
        RequestQuery(
          mode: RequestMode.approval,
          filters: {
            'approvalStatusFilter': [status],
            RequestEmployeeFilter.selectionKey: employees,
          },
        ),
      );
      expect(result, isA<Success<Object?>>());
      final request = urls.last;
      expect(request.path, endsWith('/approval/$endpoint'));
      expect(request.queryParameters['executor'], '7');
      expect(request.queryParameters.containsKey('employee'), isFalse);
      expect(
        request.queryParameters.containsKey(RequestEmployeeFilter.selectionKey),
        isFalse,
      );
      expect(
        request.queryParametersAll['employee.id'],
        employees.isEmpty
            ? isNull
            : employees.map((employee) => employee.id.toString()).toList(),
      );
    }
  });

  test('working location filters encode IDs for both request modes', () async {
    client.response = {
      'content': [],
      'number': 0,
      'size': 10,
      'total_elements': 0,
      'total_pages': 0,
    };
    const home = RequestReference(id: 3, label: 'Home');
    const clientSite = RequestReference(id: 4, label: 'Client site');
    for (final (mode, status, endpoint) in [
      (RequestMode.submission, 'PENDING', '/attendance/wfh'),
      (RequestMode.approval, 'PENDING', '/approval/pending'),
      (RequestMode.approval, 'APPROVED', '/approval/history'),
    ]) {
      final statusKey = mode == RequestMode.submission
          ? 'statusFilter'
          : 'approvalStatusFilter';
      for (final locations in [
        [home, clientSite],
        [home],
        <RequestReference>[],
      ]) {
        final result = await repository.list(
          RequestQuery(
            mode: mode,
            filters: {
              statusKey: [status],
              'periodFrom': '2026-12-01',
              WorkFromHomeLocationFilter.selectionKey: locations,
              if (mode == RequestMode.approval) 'employeeFilterId': 42,
            },
          ),
        );
        expect(result, isA<Success<Object?>>());
        final call = client.calls.last;
        expect(call.path, endsWith(endpoint));
        expect(
          call.values,
          isNot(contains(WorkFromHomeLocationFilter.selectionKey)),
        );
        expect(
          call.values['workingLocation.id'],
          locations.isEmpty
              ? isNull
              : locations.map((item) => item.id).toList(),
        );
        expect(call.values['dateFrom.gte'], '2026-12-01');
        if (mode == RequestMode.approval) {
          expect(call.values['employee.id'], [42]);
        }
      }
    }
  });
}
