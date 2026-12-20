import 'package:gasione_core_starter/gasione_core_starter.dart';

/// Legacy attendance photos use the file API. Media objects use the media API.
const legacyAttendanceAttachmentId = -1;

abstract final class AttendanceAttachmentModel {
  static List<RequestAttachment> decode(
    Map<String, dynamic> row,
    DateTime recordedAt,
  ) {
    final attachments = <RequestAttachment>[];
    final metadata = _transactionMetadata(row, recordedAt);

    if (row['medias'] case final List medias) {
      for (final item in medias) {
        if (item is! Map) continue;
        final media = Map<String, dynamic>.from(item);
        final name = _nonEmptyString(media['name']);
        if (name == null) continue;
        attachments.add(
          RequestAttachment(
            id: media['id'] is int ? media['id'] as int : 0,
            name: name,
            contentType:
                _nonEmptyString(media['content_type']) ??
                'application/octet-stream',
            size: media['size'] is num ? (media['size'] as num).toInt() : 0,
            metadata: requestAttachmentMetadata(media) ?? metadata,
            property: requestAttachmentProperty(media),
          ),
        );
      }
    }

    final legacyName = _nonEmptyString(row['attachment']);
    if (legacyName != null &&
        !attachments.any((item) => item.name == legacyName)) {
      // Legacy attendance attachments are captured as photos. When the
      // stored name has an extension, the generic preview infers the MIME type.
      final fileName = legacyName.split('/').last;
      attachments.add(
        RequestAttachment(
          id: legacyAttendanceAttachmentId,
          name: legacyName,
          contentType: fileName.contains('.')
              ? 'application/octet-stream'
              : 'image/jpeg',
          size: 0,
          metadata: metadata,
        ),
      );
    }
    return List.unmodifiable(attachments);
  }

  static RequestAttachmentMetadata _transactionMetadata(
    Map<String, dynamic> row,
    DateTime recordedAt,
  ) {
    final coordinates = _nonEmptyString(row['location'])?.split(',');
    final validCoordinates =
        coordinates != null &&
        coordinates.length == 2 &&
        double.tryParse(coordinates.first.trim()) != null &&
        double.tryParse(coordinates.last.trim()) != null;
    return RequestAttachmentMetadata(
      latitude: validCoordinates ? coordinates.first.trim() : null,
      longitude: validCoordinates ? coordinates.last.trim() : null,
      address: _nonEmptyString(row['location_str']),
      createdAt: recordedAt,
    );
  }

  static String? _nonEmptyString(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;
}
