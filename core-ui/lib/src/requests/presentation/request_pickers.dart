import 'package:flutter/widgets.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../pickers/picker_definition.dart';
import 'request_file_picker.dart';
import 'request_reference_picker_content.dart';

/// Shared request pickers, independent of business feature packages. Features pass
/// their filters through PickerRequest.arguments and own action eligibility.
List<PickerDefinitionBase> requestPickers(
  RequestReferenceRepository references,
) => [
  PickerDefinition<RequestAttachmentSelection>.dialog(
    key: RequestPickerKeys.attachment,
    shrinkWrap: true,
    contentBuilder: (_, _) => const RequestFilePicker(),
  ),
  for (final entry in {
    RequestPickerKeys.employee: RequestReferenceKind.employee,
    RequestPickerKeys.subordinate: RequestReferenceKind.subordinate,
    RequestPickerKeys.workingLocation: RequestReferenceKind.workingLocation,
    RequestPickerKeys.shift: RequestReferenceKind.shift,
  }.entries)
    PickerDefinition.dialog(
      key: entry.key,
      contentBuilder: (context, request) => RequestReferencePickerContent(
        repository: references,
        kind: entry.value,
        filters: request.arguments,
        onSelected: (value) => Navigator.pop(context, value),
      ),
    ),
];
