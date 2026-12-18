import 'dart:convert';

import 'package:dio/dio.dart';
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
  }) => requestResult(() async {
    final mime = DioMediaType.parse(contentType);
    final data = requestObject(
      await api.upload(
        '/api/v1/media/upload',
        FormData.fromMap({
          'ext': mime.subtype,
          'file': await MultipartFile.fromFile(
            path,
            filename: name,
            contentType: mime,
          ),
        }),
      ),
    );
    return RequestAttachment(
      id: requestInt(data, 'id'),
      name: requestString(data, 'name'),
      contentType: requestString(data, 'content_type'),
      size: requestInt(data, 'size'),
      metadata: requestAttachmentMetadata(data),
    );
  });
  @override
  Future<Result<List<int>>> download(String name) => requestResult(
    () =>
        api.bytes('/api/v1/media/downloadByName/${Uri.encodeComponent(name)}'),
  );
}

RequestAttachmentMetadata? requestAttachmentMetadata(
  Map<String, dynamic> data,
) {
  Object? property = data['property'];
  if (property is String) {
    try {
      property = jsonDecode(property);
    } on FormatException {
      property = null;
    }
  }
  final fields = property is Map<Object?, Object?>
      ? property
      : const <Object?, Object?>{};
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
