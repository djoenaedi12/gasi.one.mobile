import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import 'request_api.dart';

final class ApiRequestAttachmentRepository implements AttachmentRepository {
  ApiRequestAttachmentRepository(this.api);
  final RequestApi api;
  @override
  Future<Result<RequestAttachment>> upload({
    required String path,
    required String name,
    required String contentType,
    String? documentType,
    Map<String, String> parameters = const {},
  }) => requestResult(() async {
    final mime = DioMediaType.parse(contentType);
    final fields = Map<String, String>.of(parameters);
    if (documentType != null && documentType.trim().isNotEmpty) {
      final raw = fields['property'];
      final property = raw == null || raw.trim().isEmpty
          ? <String, dynamic>{}
          : requestObject(jsonDecode(raw));
      fields['property'] = jsonEncode({
        ...property,
        'documentType': documentType.trim(),
      });
    }
    final data = requestObject(
      await api.upload(
        '/api/v1/media/upload',
        FormData.fromMap({
          ...fields,
          'ext': mime.subtype,
          'file': await MultipartFile.fromFile(
            path,
            filename: name,
            contentType: mime,
          ),
        }),
      ),
    );
    final property = Map<String, Object?>.unmodifiable({
      ..._jsonObject(fields['property']),
      ...requestAttachmentProperty(data),
    });
    if (kDebugMode) {
      debugPrint(
        '[attachment] uploaded media id=${data['id']} '
        'version=${data['version']} fields=${data.length}',
      );
    }
    return RequestAttachment(
      id: requestInt(data, 'id'),
      name: requestString(data, 'name'),
      contentType: requestString(data, 'content_type'),
      size: requestInt(data, 'size'),
      property: property,
      referenceData: Map.unmodifiable(data),
      metadata: requestAttachmentMetadata({...data, 'property': property}),
    );
  });
  @override
  Future<Result<List<int>>> download(String name) => requestResult(
    () =>
        api.bytes('/api/v1/media/downloadByName/${Uri.encodeComponent(name)}'),
  );
}

Map<String, Object?> _jsonObject(Object? value) {
  if (value is String) {
    try {
      value = jsonDecode(value);
    } on FormatException {
      return const {};
    }
  }
  if (value is! Map) return const {};
  return Map.unmodifiable({
    for (final entry in value.entries)
      if (entry.key is String) entry.key as String: entry.value,
  });
}

Map<String, Object?> requestAttachmentProperty(Map<String, dynamic> data) =>
    _jsonObject(data['property']);

/// Parses the attachmentRequirements configuration used by existing EPC forms.
List<RequestAttachmentRequirement> requestAttachmentRequirements(
  Object? config,
) {
  final requirements = _jsonObject(config)['attachmentRequirements'];
  if (requirements is! List) return const [];
  return List.unmodifiable([
    for (final requirement in requirements.whereType<Map<Object?, Object?>>())
      if (requirement['document'] case final String document
          when document.trim().isNotEmpty)
        RequestAttachmentRequirement(
          document: document.trim(),
          mandatory: requirement['mandatory'] == true,
        ),
  ]);
}

RequestAttachmentMetadata? requestAttachmentMetadata(
  Map<String, dynamic> data,
) {
  final fields = requestAttachmentProperty(data);
  String? text(Object? value) {
    final label = switch (value) {
      String value => value.trim(),
      num value => value.toString(),
      _ => '',
    };
    return label.isEmpty ? null : label;
  }

  final latitude = text(fields['latitude']);
  final longitude = text(fields['longitude']);
  final address = text(fields['address']);
  final creationTime = data['creation_time'];
  final createdAt = creationTime is String
      ? DateTime.tryParse(creationTime)
      : null;
  if (latitude == null &&
      longitude == null &&
      address == null &&
      createdAt == null) {
    return null;
  }
  return RequestAttachmentMetadata(
    latitude: latitude,
    longitude: longitude,
    address: address,
    createdAt: createdAt,
  );
}
