import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/app_bar/app_top_bar.dart';
import '../../design_system/foundations/app_spacing.dart';
import 'request_action_bar.dart';
import 'request_components.dart';

class RequestDetailScaffold extends StatelessWidget {
  const RequestDetailScaffold({
    super.key,
    required this.title,
    required this.sections,
    this.metadata,
    this.employee,
    this.history,
    this.actions = const [],
  });
  final String title;
  final RequestMetadata? metadata;
  final EmployeeIdentity? employee;
  final List<Widget> sections;
  final List<WorkflowHistoryEntry>? history;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final children = [
      if (employee != null) RequestEmployeeHeader(employee: employee!),
      if (metadata != null) RequestMetadataView(metadata: metadata!),
      ...sections,
      if (history case final entries?) RequestApprovalHistory(history: entries),
    ];
    return Scaffold(
      appBar: AppTopBar(title: title),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.md,
        ),
        itemCount: children.length,
        itemBuilder: (_, index) => children[index],
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      ),
      bottomNavigationBar: actions.isEmpty
          ? null
          : RequestActionBar(actions: actions),
    );
  }
}
