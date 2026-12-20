import 'package:flutter/widgets.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../picker_definition.dart';
import 'reference_picker_content.dart';

/// Shared reference pickers. Callers supply filters through PickerRequest.arguments.
List<PickerDefinitionBase> referencePickers(
  RequestReferenceRepository references,
) => [
  for (final entry in {
    RequestPickerKeys.employee: RequestReferenceKind.employee,
    RequestPickerKeys.subordinate: RequestReferenceKind.subordinate,
    RequestPickerKeys.workingLocation: RequestReferenceKind.workingLocation,
    RequestPickerKeys.shift: RequestReferenceKind.shift,
  }.entries)
    PickerDefinition.dialog(
      key: entry.key,
      contentBuilder: (context, request) => ReferencePickerContent(
        repository: references,
        kind: entry.value,
        filters: request.arguments,
        onSelected: (value) => Navigator.pop(context, value),
      ),
    ),
];
