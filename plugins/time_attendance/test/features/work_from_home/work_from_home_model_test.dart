import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/data/models/work_from_home_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/entities/work_from_home_draft.dart';

Map<String, dynamic> workFromHomeJson({
  String status = 'SENDBACKED',
  String nodeType = 'APPLICANT',
  List<String>? requiredRemarks,
}) => {
  'id': 11,
  'version': 4,
  'request_no': 'WFH-0011',
  'workflow_status': status,
  'employee': {'id': 7, 'name': 'Employee', 'code': 'E007', 'version': 2},
  'assignee': null,
  'assignment': false,
  'date_from': '2026-12-07',
  'date_to': '2026-12-08',
  'duration': 2,
  'working_location': {
    'id': 3,
    'name': 'Home',
    'address': 'Jl. Sudirman',
    'version': 6,
  },
  'location_str': 'Jakarta',
  'description': 'Focus work',
  'attachment': 'legacy.pdf',
  'medias': [
    {
      'id': 91,
      'version': 4,
      'name': 'evidence.pdf',
      'content_type': 'application/pdf',
      'extensions': 'pdf',
      'model_type': 'WorkFromHome',
      'model_type_id': 11,
      'size': 123,
      'property': '{"latitude":"-6.29","longitude":106.78,"address":"Jakarta"}',
      'creation_time': '2026-06-18 16:18:00',
    },
  ],
  'custom_values': [
    {
      'id': 61,
      'version': 1,
      'custom_field': {
        'id': 5,
        'name': 'Work category',
        'type': 'WorkFromHome',
        'custom_field_type': 'STRING',
        'version': 7,
      },
      'value': 'Remote',
    },
  ],
  'workflow': {
    'id': 21,
    'version': 0,
    'code': 'WF-21',
    if (requiredRemarks != null) 'route': {'required_remarks': requiredRemarks},
    'apply_date': '2026-12-07 09:00:00',
    'workflow_details': [
      {
        'id': 31,
        'node': {'id': 41, 'node_type': nodeType},
      },
    ],
    'workflow_executors': [
      {
        'id': 52,
        'version': 1,
        'node': {'id': 51, 'name': 'Manager', 'editable': false, 'version': 2},
        'executor': {'id': 8, 'name': 'Manager', 'version': 5},
      },
    ],
  },
};

void main() {
  test(
    'workflow route controls remark requirements for all supported actions',
    () {
      final request = WorkFromHomeModel.decode(
        workFromHomeJson(
          requiredRemarks: ['PULLBACKED', 'SENDBACKED', 'REJECTED', 'REVOKED'],
        ),
      );
      for (final action in [
        WorkflowAction.pullBack,
        WorkflowAction.sendBack,
        WorkflowAction.reject,
        WorkflowAction.revoke,
        WorkflowAction.revokeApproval,
      ]) {
        expect(request.requiresRemark(action), isTrue);
      }
      expect(request.requiresRemark(WorkflowAction.approve), isFalse);
      final optional = WorkFromHomeModel.decode(
        workFromHomeJson(requiredRemarks: ['REJECTED']),
      );
      expect(optional.requiresRemark(WorkflowAction.reject), isTrue);
      expect(optional.requiresRemark(WorkflowAction.pullBack), isFalse);
      expect(
        WorkFromHomeModel.decode(workFromHomeJson())
            .requiresRemark(WorkflowAction.reject),
        isFalse,
      );
    },
  );

  test('decodes installed WFH response and sent-back edit policy', () {
    final request = WorkFromHomeModel.decode(workFromHomeJson());

    expect(request.metadata.id, 11);
    expect(request.metadata.workflowId, 21);
    expect(request.metadata.status, WorkflowStatus.sentBack);
    expect(request.duration, 2.0);
    expect(request.workingLocation?.label, 'Home');
    expect(request.workingLocation?.subtitle, 'Jl. Sudirman');
    expect(request.attachments.map((item) => item.name), [
      'evidence.pdf',
      'legacy.pdf',
    ]);
    final attachmentMetadata = request.attachments.first.metadata;
    expect(attachmentMetadata?.latitude, '-6.29');
    expect(attachmentMetadata?.longitude, '106.78');
    expect(attachmentMetadata?.address, 'Jakarta');
    expect(attachmentMetadata?.createdAt, DateTime(2026, 6, 18, 16, 18));
    expect(request.attachments.last.metadata, isNull);
    expect(request.customValues, {5: 'Remote'});
    expect(request.customValueIds, {5: 61});
    expect(request.customValueVersions, {5: 1});
    expect(request.customFieldLabels, {5: 'Work category'});
    expect(request.executors.single.employee?.name, 'Manager');
    expect(request.pendingApprovers.single.name, 'Manager');
    expect(request.canEdit, true);
    expect(request.canPullBack, false);
  });

  test('sent-back request outside applicant node can be pulled back', () {
    final request = WorkFromHomeModel.decode(
      workFromHomeJson(nodeType: 'APPROVER'),
    );

    expect(request.canEdit, false);
    expect(request.canPullBack, true);
  });

  test('reads editability from the last workflow detail node', () {
    final json = workFromHomeJson(status: 'APPROVAL_PROCESS');
    final workflow = json['workflow'] as Map<String, dynamic>;
    for (final editable in [true, false, null]) {
      workflow['workflow_details'] = [
        {
          'node': {'id': 40, 'node_type': 'APPROVER', 'editable': true},
        },
        {
          'node': {'id': 41, 'node_type': 'APPROVER', 'editable': ?editable},
        },
      ];

      expect(
        WorkFromHomeModel.decode(json).metadata.workflowNodeEditable,
        editable ?? false,
      );
    }

    workflow.remove('workflow_details');
    expect(WorkFromHomeModel.decode(json).metadata.workflowNodeEditable, false);
  });

  test('encodes feature payload without leaking presentation state', () {
    final json = workFromHomeJson()
      ..['assignment'] = true
      ..['assignee'] = {'id': 9, 'name': 'Colleague', 'version': 0};
    (json['medias'] as List).add({
      'id': 92,
      'version': 0,
      'name': 'camera.jpg',
      'content_type': 'image/jpeg',
      'size': 456,
      'property': '{"documentType":"Evidence","reference":"ABC"}',
    });
    final request = WorkFromHomeModel.decode(json);
    final draft = WorkFromHomeDraft.fromRequest(request);
    final payload = WorkFromHomeModel.encode(draft, WorkflowAction.submit);

    expect(payload['workflow_status'], 'SUBMITTED');
    expect(payload['version'], 4);
    expect(payload['workflow'], json['workflow']);
    expect(
      WorkFromHomeModel.encode(draft, WorkflowAction.draft)['workflow'],
      json['workflow'],
    );
    expect(
      WorkFromHomeModel.encodeCancellation(request)['workflow'],
      json['workflow'],
    );
    expect(payload['date_from'], '2026-12-07');
    expect(payload['employee'], {
      'id': 7,
      'name': 'Employee',
      'code': 'E007',
      'version': 2,
    });
    expect(payload['assignee'], {'id': 9, 'name': 'Colleague', 'version': 0});
    expect(payload['working_location'], {
      'id': 3,
      'name': 'Home',
      'version': 6,
    });
    expect(payload['attachment'], 'legacy.pdf');
    expect(payload['medias'], json['medias']);
    expect(request.attachments[1].documentType, 'Evidence');
    expect(jsonDecode((payload['medias'] as List)[1]['property'] as String), {
      'documentType': 'Evidence',
      'reference': 'ABC',
    });
    expect((payload['custom_values'] as List).single, {
      'id': 61,
      'version': 1,
      'custom_field': (json['custom_values'] as List).single['custom_field'],
      'customized_type': 'WorkFromHome',
      'value': 'Remote',
    });
    expect((payload['workflow_executors'] as List).single, {
      'id': 52,
      'version': 1,
      'node': {'id': 51, 'version': 2},
      'executor': {'id': 8, 'name': 'Manager', 'version': 5},
    });
  });

  test(
    'terminal activity takes precedence over submission on the same node',
    () {
      for (final status in ['REJECTED', 'CANCELLED', 'REVOKED']) {
        final json = workFromHomeJson(status: status);
        (json['workflow'] as Map)['workflow_details'] = [
          {
            'id': 31,
            'node': {'id': 41, 'name': 'Applicant'},
            'workflow_status': 'SUBMITTED',
            'executed_date': '2026-12-07 09:00:00',
          },
          {
            'id': 32,
            'node': {'id': 41, 'name': 'Applicant'},
            'workflow_status': status,
            'executed_date': '2026-12-07 10:00:00',
          },
        ];
        final request = WorkFromHomeModel.decode(json);
        for (final route in const [
          <WorkflowApprovalNode>[],
          [WorkflowApprovalNode(id: 41, name: 'Applicant')],
        ]) {
          final stages = workflowApprovalStages(request, route);
          expect(stages.single.activity?.status?.wireValue, status);
        }
      }
    },
  );
}
