import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';

final class _Context implements BusinessContextProvider {
  ActiveBusinessContext? value = ActiveBusinessContext(
    company: const CompanyIdentity(
      code: 'ACME',
      baseUrl: 'https://tenant.test/epc',
    ),
    employee: const EmployeeIdentity(id: 7, name: 'Employee'),
    username: 'employee',
    serverTimezone: '+07:00',
    isManager: true,
    permissions: {},
    sessionId: 'one',
  );
  @override
  ActiveBusinessContext? get activeContext => value;
  @override
  Stream<ActiveBusinessContext?> get contextChanges => const Stream.empty();
}

final class _Api extends ApiClient {
  _Api() : super(enableLogging: false, enableRetry: false);
  Object? data;
  Map<String, dynamic>? envelope;
  RequestRetryPolicy? retryPolicy;
  Completer<void>? gate;
  final calls = <({String method, String path, Map<String, Object?> values})>[];
  Future<Map<String, dynamic>> _respond(
    String method,
    String path,
    Map<String, Object?> values,
  ) async {
    calls.add((method: method, path: path, values: values));
    await gate?.future;
    return envelope ?? {'success': true, 'data': data};
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    bool authenticated = true,
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
  }) {
    this.retryPolicy = retryPolicy;
    return _respond('GET', path, queryParameters ?? {});
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, Object?>? data,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    bool authenticated = true,
  }) => _respond('POST', path, data ?? {});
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
  }) => _respond('PUT', path, data ?? {});

  @override
  Future<Map<String, dynamic>> upload(
    String path, {
    required FormData data,
    Map<String, Object?>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    bool authenticated = true,
  }) => _respond('UPLOAD', path, {
    ...Map.fromEntries(data.fields),
    for (final file in data.files) file.key: file.value.filename,
  });
}

Map<String, Object?> _page(List<Object?> items) => {
  'content': items,
  'number': 0,
  'size': 10,
  'total_elements': items.length,
  'total_pages': 1,
};
void main() {
  late _Api api;
  late _Context context;
  late RequestApi transport;
  setUp(() {
    api = _Api();
    context = _Context();
    transport = RequestApi(client: api, context: context, headers: () => {});
  });
  tearDown(() => api.close());

  test(
    'generic workflow repository supports requests without date ranges',
    () async {
      final field = {
        'id': 9,
        'name': 'Category',
        'type': 'ExampleRequest',
        'custom_field_type': 'STRING',
        'version': 4,
        'required': true,
        'editable': true,
      };
      final record = <String, Object?>{
        'id': 11,
        'version': 2,
        'request_no': 'REQ-11',
        'workflow_status': 'DRAFTED',
        'employee': {'id': 7, 'name': 'Employee', 'version': 3},
        'description': 'Example request',
        'workflow': {
          'id': 21,
          'version': 0,
          'code': 'WF-21',
          'workflow_status': 'DRAFTED',
        },
        'custom_values': [
          {'id': 31, 'version': 2, 'custom_field': field, 'value': 'A'},
        ],
      };
      final repository =
          ApiWorkflowRequestRepository<WorkflowRequest, WorkflowRequestDraft>(
            api: transport,
            endpoint: '/api/v1/example-request',
            entityType: 'ExampleRequest',
            routeType: 'EXAMPLE_REQUEST',
            decode: WorkflowRequestModel.decode,
            encode: (draft, action) => WorkflowRequestModel.encodeDraft(
              draft,
              WorkflowRequestModel.statusFor(action),
              entityType: 'ExampleRequest',
            ),
            encodeCancellation: (request) => WorkflowRequestModel.encodeDraft(
              WorkflowRequestDraft.fromRequest(request),
              WorkflowStatus.cancelled,
              entityType: 'ExampleRequest',
            ),
          );
      api.data = _page([record]);
      final listed = await repository.list(
        RequestQuery(filters: requestPendingFilters(RequestMode.submission)),
      );
      final request =
          (listed as Success<PageResult<WorkflowRequest>>).data.content.single;
      expect(request.metadata.number, 'REQ-11');
      expect(api.calls.single.values['workflowStatus.in'], [
        'SUBMITTED',
        'APPROVAL_PROCESS',
        'SENDBACKED',
      ]);
      api.data = record;
      final result = await repository.update(
        request.metadata.id,
        WorkflowRequestDraft.fromRequest(request),
        action: WorkflowAction.submit,
      );
      expect(result, isA<Success<WorkflowRequest>>());
      final payload = api.calls.last.values;
      expect(payload['workflow_status'], 'SUBMITTED');
      expect(payload['workflow'], record['workflow']);
      expect(payload['employee'], {'id': 7, 'name': 'Employee', 'version': 3});
      expect(payload['date_from'], isNull);
      expect(payload['date_to'], isNull);
      expect((payload['custom_values'] as List).single, {
        'id': 31,
        'version': 2,
        'custom_field': field,
        'customized_type': 'ExampleRequest',
        'value': 'A',
      });
      await repository.cancel(request);
      expect(api.calls.last.values['workflow'], record['workflow']);
      expect(
        (api.calls.last.values['custom_values'] as List).single,
        (payload['custom_values'] as List).single,
      );

      api.data = _page([field]);
      final fields =
          (await repository.customFields()
                  as Success<List<CustomFieldDefinition>>)
              .data;
      api.data = record;
      await repository.create(
        WorkflowRequestDraft(
          employee: request.metadata.employee,
          description: 'New request',
          assignment: false,
          attachments: const [],
          customValues: const {9: 'B'},
          customValueIds: const {},
          customFieldDefinitions: {9: fields.single},
          executors: const [],
        ),
        action: WorkflowAction.submit,
      );
      expect((api.calls.last.values['custom_values'] as List).single, {
        'custom_field': field,
        'customized_type': 'ExampleRequest',
        'value': 'B',
      });
      expect(api.calls.last.values.containsKey('workflow'), isFalse);
    },
  );

  test(
    'uploads document type and retains additional media properties',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'request-attachment-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = await File('${directory.path}/receipt.pdf')
          .writeAsString('pdf');
      api.data = {
        'id': 1,
        'version': 0,
        'name': 'stored.pdf',
        'content_type': 'application/pdf',
        'extensions': 'pdf',
        'model_type': null,
        'model_type_id': null,
        'size': 3,
        'property': '{"address":"Jakarta"}',
      };
      final result = await ApiRequestAttachmentRepository(transport).upload(
        path: file.path,
        name: 'receipt.pdf',
        contentType: 'application/pdf',
        documentType: 'Receipt',
        parameters: {'category': 'benefit', 'property': '{"reference":"A1"}'},
      );

      final call = api.calls.single;
      expect(call.path, 'https://tenant.test/epc/api/v1/media/upload');
      expect(call.values['ext'], 'pdf');
      expect(call.values['file'], 'receipt.pdf');
      expect(call.values['category'], 'benefit');
      expect(jsonDecode(call.values['property'] as String), {
        'reference': 'A1',
        'documentType': 'Receipt',
      });
      final attachment = (result as Success<RequestAttachment>).data;
      expect(attachment.documentType, 'Receipt');
      expect(attachment.property, {
        'reference': 'A1',
        'documentType': 'Receipt',
        'address': 'Jakarta',
      });
      expect(attachment.metadata?.address, 'Jakarta');
      final payload = WorkflowRequestModel.encodeDraft(
        WorkflowRequestDraft(
          employee: const EmployeeIdentity(id: 7, name: 'Employee'),
          description: 'New request with attachment',
          assignment: false,
          attachments: [attachment],
          customValues: const {},
          customValueIds: const {},
          executors: const [],
        ),
        WorkflowStatus.submitted,
        entityType: 'ExampleRequest',
      );
      final media = (payload['medias'] as List).single as Map;
      expect(media, {
        ...(api.data as Map),
        'property': jsonEncode(attachment.property),
      });

      api.data = {
        'id': 2,
        'version': 0,
        'name': 'plain.pdf',
        'content_type': 'application/pdf',
        'size': 3,
      };
      final plain = await ApiRequestAttachmentRepository(transport).upload(
        path: file.path,
        name: 'receipt.pdf',
        contentType: 'application/pdf',
      );
      expect(api.calls.last.values, {'ext': 'pdf', 'file': 'receipt.pdf'});
      expect((plain as Success<RequestAttachment>).data.documentType, isNull);
    },
  );

  test(
    'reads legacy attachment configuration and counts mandatory documents',
    () {
      final requirements = requestAttachmentRequirements('''
      {"attachmentRequirements":[
        {"document":"Receipt","mandatory":true},
        {"document":"Invoice","mandatory":true},
        {"document":"Other","mandatory":false},
        {"document":" "},null
      ]}
    ''');
      final property = requestAttachmentProperty({
        'property': '{"attachmentDocument":" receipt ","reference":"A1"}',
      });
      final attachment = RequestAttachment(
        id: 1,
        name: 'receipt.pdf',
        contentType: 'application/pdf',
        size: 3,
        property: property,
      );
      expect(requirements.map((item) => item.document), [
        'Receipt',
        'Invoice',
        'Other',
      ]);
      expect(requirements.first.uploadedCount([attachment]), 1);
      expect(
        RequestAttachmentRequirement.missingRequired(requirements, [
          attachment,
        ]).map((item) => item.document),
        ['Invoice'],
      );
      expect(requestAttachmentRequirements('invalid json'), isEmpty);
      expect(requestAttachmentProperty({'property': 'invalid json'}), isEmpty);
    },
  );

  ApiRequestRepository<int, String> repository() => ApiRequestRepository(
    api: transport,
    endpoint: '/api/v1/feature',
    decode: (row) => row['id'] as int,
    encodeDraft: (draft, action) => {
      'name': draft,
      'workflow_status': action == WorkflowAction.draft
          ? 'DRAFTED'
          : 'SUBMITTED',
    },
    encodeQuery: (query) => {...query.filters, 'requestNo.like': query.search},
  );
  test(
    'business rejection keeps the API reason for draft and submit',
    () async {
      const message = 'Your request collide with another request';
      api.envelope = {
        'success': false,
        'message': message,
        'message_detail': [message],
        'data': null,
      };
      final repo = repository();
      for (final action in [WorkflowAction.draft, WorkflowAction.submit]) {
        final result = await repo.create('request', action: action);
        expect(result, isA<FailureResult<int>>());
        expect((result as FailureResult<int>).failure.message, message);
      }

      api.envelope = {
        'success': false,
        'message_detail': ['', 'The request period is closed'],
      };
      final updated = await repo.update(
        11,
        'request',
        action: WorkflowAction.submit,
      );
      expect(
        (updated as FailureResult<int>).failure.message,
        'The request period is closed',
      );

      api.envelope = {
        'success': false,
        'message': 'This request is no longer pending',
        'code': 'NOT_PENDING',
      };
      final approval = await repo.execute(
        const WorkflowCommand(
          action: WorkflowAction.approve,
          workflowId: 21,
          workflowReference: {'id': 21, 'version': 1},
        ),
      );
      final failure = (approval as FailureResult<void>).failure;
      expect(failure.message, 'This request is no longer pending');
      expect(failure.code, 'NOT_PENDING');
    },
  );
  test('uses installed pagination and pending approval route', () async {
    api.data = _page([
      {'id': 1},
    ]);
    final result = await repository().list(
      RequestQuery(mode: RequestMode.approval, search: 'A', sort: ['id,DESC']),
    );
    expect((result as Success<PageResult<int>>).data.content, [1]);
    expect(
      api.calls.single.path,
      'https://tenant.test/epc/api/v1/feature/approval/pending',
    );
    expect(api.calls.single.values, {
      'requestNo.like': 'A',
      'page': 0,
      'size': 10,
      'sort': ['id,DESC'],
    });
  });
  test(
    'employee picker uses the employee collection and preserves a long ID',
    () async {
      api.data = _page([
        {'id': 4294967297, 'name': 'Ana', 'code': 'EMP-7', 'version': 0},
      ]);

      final result = await ApiRequestReferenceRepository(transport)
          .list(RequestReferenceKind.employee, search: 'Ana');

      final employee =
          (result as Success<PageResult<RequestReference>>).data.content.single;
      expect(employee.id, 4294967297);
      expect(employee.label, 'Ana');
      expect(employee.version, 0);
      expect(api.calls.single.path, 'https://tenant.test/epc/api/v1/employee');
      expect(api.calls.single.values, {
        'page': 0,
        'size': 20,
        'name.like': 'Ana',
      });
    },
  );
  test('override nodes retain their owner filters and version', () async {
    api.data = [
      for (final type in [
        'EMPLOYEE',
        'ATTRIBUTE',
        'ATTRIBUTE_ORGANIZATION_OF_APPLICANT',
      ])
        {
          'id': 51,
          'name': 'Reviewer',
          'editable': false,
          'version': 2,
          'node_owner_type': type,
          'node_owners': [
            {'owner_id': 8},
            {'owner_id': 9},
          ],
        },
    ];
    final result = await ApiWorkflowReferenceRepository(transport)
        .overrideNodes(employeeId: 7, routeType: 'WORK_FROM_HOME');
    final nodes = (result as Success<List<WorkflowNode>>).data;
    expect(api.calls.single.values, {
      'employee': 7,
      'routeType': 'WORK_FROM_HOME',
    });
    for (final (index, key) in ['id', 'attribute', 'attributeDept'].indexed) {
      expect(nodes[index].editable, isFalse);
      expect(nodes[index].version, 2);
      expect(nodes[index].overrideEmployeeFilters, {
        'recordRule': 0,
        'active': '1',
        'sort': 'name,ASC',
        key: [8, 9],
      });
    }
  });

  test('an empty override owner list does not fetch every employee', () async {
    final result = await ApiRequestReferenceRepository(transport).list(
      RequestReferenceKind.employee,
      filters: {'recordRule': 0, 'id': <int>[]},
    );
    expect(
      (result as Success<PageResult<RequestReference>>).data.content,
      isEmpty,
    );
    expect(api.calls, isEmpty);
  });

  test(
    'working location picker searches the paginated location collection',
    () async {
      api.data = _page([
        {'id': 12, 'name': 'Head Office', 'address': 'Jakarta', 'version': 3},
      ]);

      final result = await ApiRequestReferenceRepository(transport)
          .list(RequestReferenceKind.workingLocation, search: 'Head');

      final location =
          (result as Success<PageResult<RequestReference>>).data.content.single;
      expect(location.id, 12);
      expect(location.label, 'Head Office');
      expect(location.subtitle, 'Jakarta');
      expect(location.version, 3);
      expect(
        api.calls.single.path,
        'https://tenant.test/epc/api/v1/working-location',
      );
      expect(api.calls.single.values, {
        'page': 0,
        'size': 20,
        'name.like': 'Head',
      });
    },
  );
  test('shift picker includes the schedule and next-day marker', () async {
    api.data = _page([
      {
        'id': 3,
        'name': 'Day shift',
        'schedule_in': '08:00:00',
        'schedule_out': '17:00:00',
        'cross_day': false,
      },
      {
        'id': 4,
        'name': 'Night shift',
        'schedule_in': '22:00:00',
        'schedule_out': '06:00:00',
        'cross_day': true,
      },
      {'id': 5, 'name': 'Day off', 'day_off': true},
      {'id': 6, 'name': 'Partial schedule', 'schedule_out': '17:00'},
    ]);
    final result = await ApiRequestReferenceRepository(transport)
        .list(RequestReferenceKind.shift);
    final shifts =
        (result as Success<PageResult<RequestReference>>).data.content;
    expect(shifts.map((shift) => shift.subtitle), [
      '08:00 – 17:00',
      '22:00 – 06:00 (+1 day)',
      null,
      '— – 17:00',
    ]);
    expect(api.calls.single.values['showInRequest'], isTrue);
  });
  test(
    'create/update keep feature payload and workflow status mapping',
    () async {
      api.data = {'id': 8};
      expect(
        await repository().create('draft', action: WorkflowAction.draft),
        isA<Success<int>>(),
      );
      expect(api.calls.last.values['workflow_status'], 'DRAFTED');
      await repository().update(8, 'submitted', action: WorkflowAction.submit);
      expect(api.calls.last.method, 'PUT');
      expect(api.calls.last.path.endsWith('/8'), true);
      expect(api.calls.last.values['workflow_status'], 'SUBMITTED');
    },
  );
  test('workflow uses existing single approval and revoke contracts', () async {
    final repo = repository();
    const workflow = {'id': 9, 'version': 1, 'code': 'WF-9'};
    const detail = {'id': 4, 'version': 0, 'seq_number': 1};
    api.data = detail;
    for (final action in [
      WorkflowAction.approve,
      WorkflowAction.reject,
      WorkflowAction.sendBack,
      WorkflowAction.pullBack,
      WorkflowAction.revokeApproval,
    ]) {
      expect(
        await repo.execute(
          WorkflowCommand(
            action: action,
            workflowId: 9,
            workflowReference: workflow,
            remark: 'test',
            sendBackDetailId: action == WorkflowAction.sendBack ? 4 : null,
          ),
        ),
        isA<Success<void>>(),
      );
      expect(api.calls.last.path.endsWith('/approval'), true);
      expect(api.calls.last.values['workflow'], workflow);
      expect(
        api.calls.last.values['workflow_detail'],
        action == WorkflowAction.sendBack ? detail : null,
      );
    }
    expect(
      api.calls
          .where((c) => c.method == 'POST')
          .map((c) => c.values['workflow_status']),
      ['APPROVED', 'REJECTED', 'SENDBACKED', 'PULLBACKED', 'REVOKED'],
    );
    expect(
      api.calls.singleWhere((c) => c.method == 'GET').path,
      endsWith('/api/v1/workflow/detail/4'),
    );
    await repo.execute(
      const WorkflowCommand(action: WorkflowAction.revoke, workflowId: 9),
    );
    expect(api.calls.last.method, 'GET');
    expect(api.calls.last.path.endsWith('/revoked-request'), true);
    expect(api.retryPolicy, RequestRetryPolicy.never);
  });

  test(
    'loads a versioned workflow before executing an action on a summary',
    () async {
      const workflow = {'id': 9, 'version': 0, 'code': 'WF-9'};
      api.data = {'workflow': workflow};
      final result = await repository().execute(
        const WorkflowCommand(action: WorkflowAction.pullBack, workflowId: 9),
      );
      expect(result, isA<Success<void>>());
      expect(api.calls.first.path, endsWith('/api/v1/feature/get'));
      expect(api.calls.first.values, {'workflow': 9});
      expect(api.calls.last.method, 'POST');
      expect(api.calls.last.values['workflow'], workflow);
      api.calls.clear();
      api.data = {
        'workflow': {'id': 9},
      };
      final invalid = await repository().execute(
        const WorkflowCommand(action: WorkflowAction.pullBack, workflowId: 9),
      );
      expect(
        (invalid as FailureResult<void>).failure,
        isA<InvalidResponseFailure>(),
      );
      expect(api.calls.single.method, 'GET');
    },
  );
  test(
    'old company response is discarded and no-session requests fail closed',
    () async {
      api.gate = Completer<void>();
      api.data = {'id': 1};
      final pending = repository().find(1);
      await Future<void>.delayed(Duration.zero);
      context.value = null;
      api.gate!.complete();
      expect(
        (await pending as FailureResult<int>).failure,
        isA<CancelledFailure>(),
      );
      final count = api.calls.length;
      expect(
        (await repository().find(1) as FailureResult<int>).failure,
        isA<UnauthorizedFailure>(),
      );
      expect(api.calls.length, count);
    },
  );
  test('malformed pagination maps to InvalidResponseFailure', () async {
    api.data = {'content': <Object?>[], 'number': 'bad'};
    expect(
      (await repository().list(
        RequestQuery(),
      ) as FailureResult<PageResult<int>>).failure,
      isA<InvalidResponseFailure>(),
    );
  });
  test(
    'custom fields preserve enumeration values and newline list choices',
    () async {
      api.data = _page([
        {
          'id': 1,
          'name': 'Choice',
          'custom_field_type': 'ENUMERATION',
          'required': true,
          'editable': false,
          'description': 'Choose a category',
          'min_length': 1,
          'max_length': 20,
          'custom_field_enumerations': [
            {'name': 'First', 'enumeration': 3},
          ],
        },
        {
          'id': 2,
          'name': 'List',
          'custom_field_type': 'LIST',
          'required': false,
          'editable': true,
          'possible_values': 'A\r\nB',
        },
      ]);
      final result = await ApiRequestCustomFieldRepository(transport)
          .fields('Feature');
      final fields = (result as Success<List<CustomFieldDefinition>>).data;
      expect(fields.first.options.single.value, '3');
      expect(fields.first.options.single.label, 'First');
      expect(fields.first.description, 'Choose a category');
      expect(fields.first.editable, isFalse);
      expect(fields.first.minLength, 1);
      expect(fields.first.maxLength, 20);
      expect(fields.last.options.map((o) => o.value), ['A', 'B']);
    },
  );
}
