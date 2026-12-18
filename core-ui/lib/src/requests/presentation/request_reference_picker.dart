import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../pickers/app_picker_dialog.dart';
import '../../pickers/app_picker_sheet.dart';
import '../localization/request_localizations.dart';
import 'request_reference_picker_content.dart';

/// Page wrapper for reference picker content; modal wrappers share the content.
class RequestReferencePicker extends StatelessWidget {
  const RequestReferencePicker({
    super.key,
    required this.title,
    required this.repository,
    required this.kind,
    this.filters = const {},
    this.isEligible,
  });
  final String title;
  final RequestReferenceRepository repository;
  final RequestReferenceKind kind;
  final Map<String, Object?> filters;
  final bool Function(RequestReference)? isEligible;

  /// Opens a modal picker without nesting a Scaffold inside the sheet.
  static Future<RequestReference?> showModal(
    BuildContext context, {
    required String title,
    required RequestReferenceRepository repository,
    required RequestReferenceKind kind,
    Map<String, Object?> filters = const {},
    bool Function(RequestReference)? isEligible,
  }) => AppPickerSheet.show<RequestReference>(
    context,
    title: title,
    builder: (context) => RequestReferencePickerContent(
      repository: repository,
      kind: kind,
      filters: filters,
      isEligible: isEligible,
      onSelected: (value) => Navigator.of(context).pop(value),
    ),
  );

  /// Opens the same reference content as a centered dialog.
  static Future<RequestReference?> showDialog(
    BuildContext context, {
    required String title,
    required RequestReferenceRepository repository,
    required RequestReferenceKind kind,
    Map<String, Object?> filters = const {},
    bool Function(RequestReference)? isEligible,
  }) => AppPickerDialog.show<RequestReference>(
    context,
    title: title,
    builder: (context) => RequestReferencePickerContent(
      repository: repository,
      kind: kind,
      filters: filters,
      isEligible: isEligible,
      onSelected: (value) => Navigator.of(context).pop(value),
    ),
  );

  /// Returns the applied selection, an empty list on Clear, or null on close.
  static Future<List<RequestReference>?> showMultiSelectDialog(
    BuildContext context, {
    required String title,
    required RequestReferenceRepository repository,
    required RequestReferenceKind kind,
    List<RequestReference> initialSelection = const [],
    Map<String, Object?> filters = const {},
  }) {
    final selected = {for (final item in initialSelection) item.id: item};
    return AppPickerDialog.show<List<RequestReference>>(
      context,
      title: title,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final strings = RequestLocalizations.of(context);
          final navigator = Navigator.of(context);
          return Column(
            children: [
              Expanded(
                child: RequestReferencePickerContent(
                  repository: repository,
                  kind: kind,
                  filters: filters,
                  selectedIds: selected.keys.toSet(),
                  onSelected: (item) => setState(() {
                    if (selected.containsKey(item.id)) {
                      selected.remove(item.id);
                    } else {
                      selected[item.id] = item;
                    }
                  }),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(
                      child: AppButton.outline(
                        label: strings.clear,
                        onPressed: () =>
                            navigator.pop(const <RequestReference>[]),
                      ),
                    ),
                    Expanded(
                      child: AppButton.primary(
                        label: strings.applySelection(selected.length),
                        onPressed: () => navigator.pop(
                          List<RequestReference>.unmodifiable(selected.values),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: RequestReferencePickerContent(
      repository: repository,
      kind: kind,
      filters: filters,
      isEligible: isEligible,
      onSelected: (value) => Navigator.of(context).pop(value),
    ),
  );
}
