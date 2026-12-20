import 'package:flutter/material.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/feedback/app_field_skeleton.dart';
import '../../design_system/components/inputs/app_switch.dart';
import '../../design_system/components/surfaces/app_form_section.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../localization/l10n/app_localizations.dart';
import '../localization/request_localizations.dart';
import 'request_approval_timeline.dart';
import 'request_page_skeleton.dart';

typedef RequestSkeletonSection = ({String title, int fieldCount});

/// Shared loading layout for the request form and its read-only detail.
class RequestScreenSkeleton extends StatelessWidget {
  const RequestScreenSkeleton.form({
    super.key,
    required this.fieldSections,
    required this.showMetadata,
    required this.showRequestedFor,
    this.showAssignee = false,
    this.customFieldCount = 0,
  }) : readOnly = false;

  const RequestScreenSkeleton.detail({super.key, required this.fieldSections})
    : readOnly = true,
      showMetadata = true,
      showRequestedFor = true,
      showAssignee = false,
      customFieldCount = 0;

  final List<RequestSkeletonSection> fieldSections;
  final bool readOnly;
  final bool showMetadata;
  final bool showRequestedFor;
  final bool showAssignee;
  final int customFieldCount;

  Widget get _field => readOnly
      ? const AppFieldSkeleton.detail()
      : const AppFieldSkeleton.input();

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    final labels = strings;
    return RequestPageSkeleton(
      showMetadata: showMetadata,
      sections: [
        if (showRequestedFor)
          AppFormSection(
            title: strings.requestedFor,
            children: [
              if (readOnly)
                AppText(strings.self)
              else ...[
                AppSwitch(
                  value: showAssignee,
                  label: strings.assignment,
                  onChanged: null,
                ),
                if (showAssignee) _field,
              ],
            ],
          ),
        for (final section in fieldSections)
          AppFormSection(
            title: section.title,
            children: [for (var i = 0; i < section.fieldCount; i++) _field],
          ),
        AppFormSection(
          title: strings.reasonAndAttachment,
          children: [
            if (readOnly) ...[
              _field,
              _field,
            ] else ...[
              const AppFieldSkeleton.input(inputHeight: 104),
              AppButton.outline(
                label: AppLocalizations.of(context).addAttachment,
                icon: Icons.add,
                expand: true,
                onPressed: null,
              ),
            ],
          ],
        ),
        if (customFieldCount > 0)
          AppFormSection(
            title: strings.additionalInformation,
            children: [for (var i = 0; i < customFieldCount; i++) _field],
          ),
        AppFormSection(
          title: labels.approvalFlow,
          children: [
            if (readOnly) const RequestApprovalTimelineSkeleton() else _field,
          ],
        ),
        if (readOnly)
          AppFormSection(
            title: labels.approvalHistory,
            collapsible: true,
            children: const [],
          ),
      ],
    );
  }
}
