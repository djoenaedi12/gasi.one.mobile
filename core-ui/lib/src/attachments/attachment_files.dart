import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:mime/mime.dart';
import 'package:share_plus/share_plus.dart';

String attachmentMimeType(RequestAttachment attachment) {
  final mimeType = attachment.contentType.split(';').first.trim().toLowerCase();
  if (mimeType.isEmpty || mimeType == 'application/octet-stream') {
    return lookupMimeType(attachment.name) ?? 'application/octet-stream';
  }
  return mimeType;
}

bool isImageAttachment(RequestAttachment attachment) =>
    attachmentMimeType(attachment).startsWith('image/');

String attachmentFileName(RequestAttachment attachment) {
  final name = attachment.name.split(RegExp(r'[/\\]')).last.trim();
  return name.isEmpty || name == '.' || name == '..' ? 'attachment' : name;
}

Future<void> saveAttachment(
  RequestAttachment attachment,
  List<int> data,
) async {
  await FilePicker.saveFile(
    fileName: attachmentFileName(attachment),
    bytes: data is Uint8List ? data : Uint8List.fromList(data),
    mimeType: attachmentMimeType(attachment),
  );
}

Future<void> shareAttachment(
  BuildContext context,
  RequestAttachment attachment,
  List<int> data,
) async {
  final box = context.findRenderObject();
  final origin = box is RenderBox && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
  final name = attachmentFileName(attachment);
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(
          data is Uint8List ? data : Uint8List.fromList(data),
          mimeType: attachmentMimeType(attachment),
          name: name,
        ),
      ],
      fileNameOverrides: [name],
      sharePositionOrigin: origin,
    ),
  );
}
