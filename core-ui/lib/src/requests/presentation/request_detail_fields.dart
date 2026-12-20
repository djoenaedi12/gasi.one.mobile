import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../attachments/attachments_view.dart';
import '../../design_system/components/surfaces/app_form_section.dart';
import '../../design_system/components/typography/app_detail_value.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../localization/request_localizations.dart';

/// Common read-only form sections with feature-specific sections in between.
class RequestDetailFields extends StatelessWidget {
  const RequestDetailFields({
    super.key,
    required this.request,
    required this.download,
    required this.sections,
  });

  final WorkflowRequest request;
  final Future<Result<List<int>>> Function(RequestAttachment) download;
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    return Column(
      spacing: AppSpacing.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFormSection(
          title: strings.requestedFor,
          children: [
            AppText(
              _displayValue(
                request.assignment ? request.assignee?.name : strings.self,
              ),
            ),
          ],
        ),
        ...sections,
        AppFormSection(
          title: strings.reasonAndAttachment,
          children: [
            AppDetailValue(strings.reason, request.description),
            AttachmentsView(
              title: strings.attachments,
              attachments: request.attachments,
              requirements: request.attachmentRequirements,
              download: download,
            ),
          ],
        ),
      ],
    );
  }
}

String _displayValue(String? value) =>
    value == null || value.trim().isEmpty ? '—' : value;
