import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/inputs/app_picker_form_field.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../localization/l10n/app_localizations.dart';

/// The override nodes returned by the workflow API require an approver.
class RequestOverrideFields extends StatelessWidget {
  const RequestOverrideFields({
    super.key,
    required this.executors,
    required this.onPick,
    required this.onChanged,
  });

  final List<WorkflowOverrideExecutor> executors;
  final Future<EmployeeIdentity?> Function(WorkflowOverrideExecutor) onPick;
  final void Function(int, EmployeeIdentity?) onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (final executor in executors)
          AppPickerFormField<EmployeeIdentity>(
            key: ValueKey(executor.nodeId),
            label: executor.nodeName,
            hint: strings.selectResource(executor.nodeName),
            value: executor.employee,
            labelOf: (employee) => employee.name,
            requiredIndicator: true,
            validator: (value) => value == null ? strings.requiredValue : null,
            onPick: (_) => onPick(executor),
            onChanged: (employee) => onChanged(executor.nodeId, employee),
          ),
      ],
    );
  }
}
