import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../localization/l10n/time_attendance_localizations.dart';
import '../domain/attendance_request.dart';

/// Common read-only form sections with feature-specific sections in between.
class AttendanceRequestDetailFields extends StatelessWidget {
  const AttendanceRequestDetailFields({
    super.key,
    required this.request,
    required this.download,
    required this.sections,
  });

  final AttendanceRequest request;
  final Future<Result<List<int>>> Function(RequestAttachment) download;
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return Column(
      spacing: AppSpacing.sm,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RequestFormSection(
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
        RequestFormSection(
          title: strings.reasonAndAttachment,
          children: [
            RequestDetailValue(strings.reason, request.description),
            RequestAttachmentsView(
              title: strings.attachments,
              attachments: request.attachments,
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
