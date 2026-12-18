import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart'
    show requestAttachmentMetadata;

import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';

abstract final class AttendanceRequestModel {
  static AttendanceRequest decode(
    Map<String, dynamic> json, {
    required String fromKey,
    String? toKey,
  }) {
    final workflow = _objectOrEmpty(json['workflow']);
    final rawRequiredRemarks = _objectOrEmpty(
      workflow['route'],
    )['required_remarks'];
    final employee = _employee(_object(json['employee']));
    final status = WorkflowStatus.parse(_string(json, 'workflow_status'));
    final workflowDetails = _objects(workflow['workflow_details']);
    final lastDetail = workflowDetails.isEmpty ? null : workflowDetails.last;
    final lastNode = _objectOrEmpty(lastDetail?['node']);
    final customValues = <int, String?>{};
    final customValueIds = <int, int>{};
    final customFieldLabels = <int, String>{};
    for (final value in _objects(json['custom_values'])) {
      final field = _object(value['custom_field']);
      final fieldId = _int(field, 'id');
      customValues[fieldId] = value['value']?.toString();
      if (value['id'] is int) customValueIds[fieldId] = value['id'] as int;
      if (field['name'] case final String name when name.isNotEmpty) {
        customFieldLabels[fieldId] = name;
      }
    }

    final attachments = <RequestAttachment>[
      for (final media in _objects(json['medias']))
        RequestAttachment(
          id: _int(media, 'id'),
          name: _string(media, 'name'),
          contentType:
              media['content_type'] as String? ?? 'application/octet-stream',
          size: (media['size'] as num?)?.toInt() ?? 0,
          metadata: requestAttachmentMetadata(media),
        ),
    ];
    final legacyAttachment = json['attachment'] as String?;
    if (legacyAttachment?.isNotEmpty == true &&
        !attachments.any((item) => item.name == legacyAttachment)) {
      attachments.add(
        RequestAttachment(
          id: -1,
          name: legacyAttachment!,
          contentType: 'application/octet-stream',
          size: 0,
        ),
      );
    }

    final rawExecutors = _objects(
      workflow['workflow_executors'] ?? json['workflow_executors'],
    );

    return AttendanceRequest(
      metadata: RequestMetadata(
        id: _int(json, 'id'),
        number: json['request_no'] as String? ?? '',
        status: status,
        employee: employee,
        workflowId: workflow['id'] as int?,
        workflowNodeEditable: lastNode['editable'] == true,
        createdAt: _dateTimeOrNull(
          workflow['apply_date'] ?? json['creation_time'],
        ),
      ),
      dateFrom: DateTime.parse(_string(json, fromKey)),
      dateTo: DateTime.parse(_string(json, toKey ?? fromKey)),
      description: json['description'] as String? ?? '',
      assignment: json['assignment'] == true,
      assignee: json['assignee'] == null
          ? null
          : _employee(_object(json['assignee'])),
      attachments: List.unmodifiable(attachments),
      customValues: customValues,
      customValueIds: customValueIds,
      customFieldLabels: customFieldLabels,
      executors: [for (final row in rawExecutors) _executor(row)],
      pendingApprovers: _pendingApprovers(
        workflowDetails,
        rawExecutors,
        status,
      ),
      workflowDetails: [
        for (final detail in workflowDetails)
          if (detail['id'] case final int id) _workflowDetail(id, detail),
      ],
      requiredRemarks: {
        if (rawRequiredRemarks is List)
          for (final status in WorkflowStatus.values)
            if (rawRequiredRemarks.contains(status.wireValue)) status,
      },
      version: (json['version'] as num?)?.toInt(),
      legacyAttachment: legacyAttachment,
      sentBackToApplicant:
          status == WorkflowStatus.sentBack &&
          lastNode['node_type'] == 'APPLICANT',
    );
  }

  static WorkflowStatus statusFor(WorkflowAction action) =>
      action == WorkflowAction.draft
      ? WorkflowStatus.drafted
      : WorkflowStatus.submitted;

  static Map<String, Object?> encodeDraft(
    AttendanceRequestDraft draft,
    WorkflowStatus status, {
    required String entityType,
    required String fromKey,
    String? toKey,
  }) => {
    if (draft.requestId != null) 'id': draft.requestId,
    if (draft.version != null) 'version': draft.version,
    if (draft.requestNumber != null) 'request_no': draft.requestNumber,
    if (draft.workflowId != null) 'workflow': {'id': draft.workflowId},
    'workflow_status': status.wireValue,
    'employee': _employeeJson(draft.employee),
    'assignee': draft.assignee == null ? null : _employeeJson(draft.assignee!),
    'assignment': draft.assignment,
    fromKey: date(draft.dateFrom),
    ?toKey: date(draft.dateTo),
    'description': draft.description,
    'attachment': draft.attachments.any((item) => item.id < 0)
        ? draft.legacyAttachment
        : null,
    'medias': [
      for (final item in draft.attachments.where((item) => item.id > 0))
        {
          'id': item.id,
          'name': item.name,
          'content_type': item.contentType,
          'size': item.size,
        },
    ],
    'custom_values': [
      for (final entry in draft.customValues.entries)
        {
          if (draft.customValueIds[entry.key] != null)
            'id': draft.customValueIds[entry.key],
          'custom_field': {'id': entry.key},
          'customized_type': entityType,
          'value': entry.value,
        },
    ],
    'workflow_executors': [
      for (final executor in draft.executors)
        {
          'node': {'id': executor.nodeId},
          'executor': executor.employee == null
              ? null
              : _employeeJson(executor.employee!),
        },
    ],
    'parameters': {'remark': draft.remark},
  };

  static WorkflowHistoryEntry _workflowDetail(
    int id,
    Map<String, dynamic> detail,
  ) {
    final node = _objectOrEmpty(detail['node']);
    final executor = detail['executor'];
    return WorkflowHistoryEntry(
      id: id,
      nodeId: node['id'] as int?,
      nodeName: node['name'] as String?,
      status: WorkflowStatus.values
          .where((status) => status.wireValue == detail['workflow_status'])
          .firstOrNull,
      executor:
          executor is Map && executor['id'] is int && executor['name'] is String
          ? _employee(_object(executor))
          : null,
      executedAt: _dateTimeOrNull(detail['executed_date']),
      remark: detail['remark'] as String?,
    );
  }

  static AttendanceRequestExecutor decodeOverrideNode(
    Map<String, dynamic> json,
  ) => AttendanceRequestExecutor(
    nodeId: _int(json, 'id'),
    nodeName: json['name'] as String? ?? '',
    editable: json['editable'] == true,
  );

  static AttendanceRequestExecutor _executor(Map<String, dynamic> json) {
    final node = _object(json['node']);
    return AttendanceRequestExecutor(
      nodeId: _int(node, 'id'),
      nodeName: node['name'] as String? ?? '',
      editable: node['editable'] == true,
      employee: json['executor'] == null
          ? null
          : _employee(_object(json['executor'])),
    );
  }

  static List<EmployeeIdentity> _pendingApprovers(
    List<Map<String, dynamic>> details,
    List<Map<String, dynamic>> executors,
    WorkflowStatus status,
  ) {
    final pending = <EmployeeIdentity>[];
    for (final detail in details) {
      if (detail['executor'] == null || detail['executed_date'] != null) {
        continue;
      }
      final detailStatus = detail['workflow_status'] as String?;
      if (detailStatus != null &&
          detailStatus != WorkflowStatus.submitted.wireValue &&
          detailStatus != WorkflowStatus.approvalProcess.wireValue) {
        continue;
      }
      pending.add(_employee(_object(detail['executor'])));
    }
    if (pending.isEmpty &&
        const {
          WorkflowStatus.submitted,
          WorkflowStatus.approvalProcess,
          WorkflowStatus.sentBack,
        }.contains(status)) {
      for (final executor in executors) {
        if (executor['executor'] != null) {
          pending.add(_employee(_object(executor['executor'])));
        }
      }
    }
    final unique = <int, EmployeeIdentity>{};
    for (final employee in pending) {
      unique.putIfAbsent(employee.id, () => employee);
    }
    return unique.values.toList(growable: false);
  }

  static RequestReference reference(
    Map<String, dynamic> json, {
    String? subtitle,
  }) => RequestReference(
    id: _int(json, 'id'),
    label: _string(json, 'name'),
    code: json['code'] as String?,
    subtitle: subtitle ?? json['address'] as String?,
    version: json['version'] is int ? json['version'] as int : null,
  );

  static EmployeeIdentity _employee(Map<String, dynamic> json) =>
      EmployeeIdentity(
        id: _int(json, 'id'),
        name: _string(json, 'name'),
        number: json['code'] as String?,
        version: json['version'] is int ? json['version'] as int : null,
      );

  static Map<String, Object?> _employeeJson(EmployeeIdentity value) => {
    'id': value.id,
    'name': value.name,
    if (value.number != null) 'code': value.number,
    if (value.version != null) 'version': value.version,
  };

  static String date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  static DateTime? _dateTimeOrNull(Object? value) =>
      value is String && value.isNotEmpty ? DateTime.tryParse(value) : null;

  static Map<String, dynamic> _object(Object? value) {
    if (value is! Map) throw const FormatException('Expected an object.');
    return Map<String, dynamic>.from(value);
  }

  static Map<String, dynamic> _objectOrEmpty(Object? value) =>
      value == null ? <String, dynamic>{} : _object(value);

  static List<Map<String, dynamic>> _objects(Object? value) {
    if (value == null) return const [];
    if (value is! List) throw const FormatException('Expected a list.');
    return [for (final item in value) _object(item)];
  }

  static int _int(Map<String, dynamic> value, String key) {
    final item = value[key];
    if (item is! num) throw FormatException('Invalid $key.');
    return item.toInt();
  }

  static String _string(Map<String, dynamic> value, String key) {
    final item = value[key];
    if (item is! String) throw FormatException('Invalid $key.');
    return item;
  }
}
