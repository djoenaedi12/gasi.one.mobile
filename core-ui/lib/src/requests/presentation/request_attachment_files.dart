import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:mime/mime.dart';

String requestAttachmentMimeType(RequestAttachment attachment) {
  final mimeType = attachment.contentType.split(';').first.trim().toLowerCase();
  if (mimeType.isEmpty || mimeType == 'application/octet-stream') {
    return lookupMimeType(attachment.name) ?? 'application/octet-stream';
  }
  return mimeType;
}

bool isImageAttachment(RequestAttachment attachment) =>
    requestAttachmentMimeType(attachment).startsWith('image/');

String requestAttachmentFileName(RequestAttachment attachment) {
  final name = attachment.name.split(RegExp(r'[/\\]')).last.trim();
  return name.isEmpty || name == '.' || name == '..' ? 'attachment' : name;
}

Future<void> saveRequestAttachment(
  RequestAttachment attachment,
  List<int> data,
) async {
  await FilePicker.saveFile(
    fileName: requestAttachmentFileName(attachment),
    bytes: data is Uint8List ? data : Uint8List.fromList(data),
    mimeType: requestAttachmentMimeType(attachment),
  );
}
