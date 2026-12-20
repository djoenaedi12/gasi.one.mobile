import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import 'api_request_attachment_repository.dart';
import 'request_api.dart';

abstract final class WorkflowRequestModel {
  static WorkflowRequest decode(Map<String, dynamic> json) {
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
    final customFieldDefinitions = <int, CustomFieldDefinition>{};
    final customValueVersions = <int, int>{};
    for (final value in _objects(json['custom_values'])) {
      final field = requestCustomField(
        _object(value['custom_field']),
        partial: true,
      );
      final fieldId = field.id;
      customValues[fieldId] = value['value']?.toString();
      if (value['id'] is int) customValueIds[fieldId] = value['id'] as int;
      if (value['version'] case final int version) {
        customValueVersions[fieldId] = version;
      }
      if (field.name.isNotEmpty) customFieldLabels[fieldId] = field.name;
      customFieldDefinitions[fieldId] = field;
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
          property: requestAttachmentProperty(media),
          referenceData: Map.unmodifiable(media),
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

    return WorkflowRequest(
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
      description: json['description'] as String? ?? '',
      assignment: json['assignment'] == true,
      assignee: json['assignee'] == null
          ? null
          : _employee(_object(json['assignee'])),
      attachments: List.unmodifiable(attachments),
      customValues: customValues,
      customValueIds: customValueIds,
      customFieldLabels: customFieldLabels,
      customFieldDefinitions: customFieldDefinitions,
      customValueVersions: customValueVersions,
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
      workflowReference: workflow,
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
    WorkflowRequestDraft draft,
    WorkflowStatus status, {
    required String entityType,
  }) => {
    if (draft.requestId != null) 'id': draft.requestId,
    if (draft.version != null) 'version': draft.version,
    if (draft.requestNumber != null) 'request_no': draft.requestNumber,
    if (draft.workflowId != null)
      'workflow': _workflowReference(draft, entityType),
    'workflow_status': status.wireValue,
    'employee': _employeeJson(draft.employee),
    'assignee': draft.assignee == null ? null : _employeeJson(draft.assignee!),
    'assignment': draft.assignment,
    'description': draft.description,
    'attachment': draft.attachments.any((item) => item.id < 0)
        ? draft.legacyAttachment
        : null,
    'medias': [
      for (final item in draft.attachments.where((item) => item.id > 0))
        _mediaReference(item),
    ],
    'custom_values': [
      for (final entry in draft.customValues.entries)
        {
          if (draft.customValueIds[entry.key] != null)
            'id': draft.customValueIds[entry.key],
          if (draft.customValueVersions[entry.key] != null)
            'version': draft.customValueVersions[entry.key],
          'custom_field': _customFieldReference(
            entry.key,
            draft.customFieldDefinitions[entry.key],
            entityType,
          ),
          'customized_type': entityType,
          'value': entry.value,
        },
    ],
    'workflow_executors': [
      for (final executor in draft.executors)
        {
          if (executor.id != null) 'id': executor.id,
          if (executor.version != null) 'version': executor.version,
          'node': {
            'id': executor.nodeId,
            if (executor.node.version != null) 'version': executor.node.version,
          },
          'executor': executor.employee == null
              ? null
              : _employeeJson(executor.employee!),
        },
    ],
    'parameters': {'remark': draft.remark},
  };

  static Map<String, Object?> _mediaReference(RequestAttachment attachment) {
    final reference = {
      ...attachment.referenceData,
      'id': attachment.id,
      'name': attachment.name,
      'content_type': attachment.contentType,
      'size': attachment.size,
      if (attachment.property.isNotEmpty)
        'property': jsonEncode(attachment.property),
    };
    if (kDebugMode) {
      debugPrint(
        '[attachment] save media id=${attachment.id} '
        'version=${reference['version']} fields=${reference.length}',
      );
    }
    return reference;
  }

  static Map<String, Object?> _workflowReference(
    WorkflowRequestDraft draft,
    String entityType,
  ) {
    final reference = {...draft.workflowReference, 'id': draft.workflowId};
    if (kDebugMode) {
      debugPrint(
        '[$entityType] save workflow id=${draft.workflowId} '
        'version=${reference['version']} fields=${reference.length}',
      );
    }
    return reference;
  }

  static Map<String, Object?> _customFieldReference(
    int id,
    CustomFieldDefinition? field,
    String entityType,
  ) => {
    ...?field?.referenceData,
    'id': id,
    if (field != null) ...{
      'type': field.referenceData['type'] ?? entityType,
      if (field.name.isNotEmpty) 'name': field.name,
      if (field.type.isNotEmpty) 'custom_field_type': field.type,
    },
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

  static WorkflowOverrideExecutor _executor(Map<String, dynamic> json) {
    return WorkflowOverrideExecutor(
      node: requestWorkflowNode(_object(json['node'])),
      id: (json['id'] as num?)?.toInt(),
      version: (json['version'] as num?)?.toInt(),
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
