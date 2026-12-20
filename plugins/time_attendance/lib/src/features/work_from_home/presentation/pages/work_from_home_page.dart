import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/requests/presentation/attendance_request_formatters.dart';
import '../../../../shared/requests/presentation/attendance_request_card.dart';
import '../../domain/entities/work_from_home.dart';
import '../../domain/entities/work_from_home_draft.dart';
import '../../domain/entities/work_from_home_location_filter.dart';
import '../../domain/repositories/work_from_home_repository.dart';
import '../widgets/work_from_home_card.dart';
import '../widgets/work_from_home_detail_fields.dart';
import '../widgets/work_from_home_formatters.dart';
import 'work_from_home_form_page.dart';

class WorkFromHomePage extends StatelessWidget {
  const WorkFromHomePage({
    super.key,
    required this.repository,
    required this.attachments,
    required this.references,
    required this.contextProvider,
  });
  final WorkFromHomeRepository repository;
  final AttachmentRepository attachments;
  final RequestReferenceRepository references;
  final BusinessContextProvider contextProvider;

  Widget _form(WorkFromHome? request) => WorkFromHomeFormPage(
    repository: repository,
    attachments: attachments,
    contextProvider: contextProvider,
    request: request,
  );

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return RequestWorkspacePage<WorkFromHome, WorkFromHomeDraft>(
      repository: repository,
      attachments: attachments,
      references: references,
      contextProvider: contextProvider,
      title: strings.workFromHome,
      newRequestLabel: strings.newWorkFromHome,
      searchHint: strings.searchRequests,
      additionalFiltersBuilder: (_, query) => [
        RequestFilterDefinition.multiSelectReference(
          title: strings.workingLocation,
          references: references,
          kind: RequestReferenceKind.workingLocation,
          selected: WorkFromHomeLocationFilter.read(query),
          selectionKey: WorkFromHomeLocationFilter.selectionKey,
        ),
      ],
      cardBuilder: (request) => WorkFromHomeCard(request: request),
      skeletonBuilder: (_) => AttendanceRequestCardSkeleton(
        detail: strings.workingLocation,
        duration: '0 ${strings.days}',
        detailIcon: Icons.home_outlined,
      ),
      formBuilder: _form,
      editTitle: strings.editWorkFromHome,
      detailFieldsBuilder: (_, request, download) =>
          WorkFromHomeDetailFields(request: request, download: download),
      detailSkeletonSections: [
        (title: strings.dates, fieldCount: 2),
        (title: strings.workLocationSection, fieldCount: 2),
      ],
      summaryFields: (_, request) => [
        (
          label: strings.dates,
          value: formatAttendanceDateRange(
            request.dateFrom,
            request.dateTo,
            strings,
          ),
        ),
        (
          label: strings.duration,
          value: formatWorkFromHomeDuration(request.duration, strings),
        ),
        if (request.workingLocation case final location?)
          (label: strings.workingLocation, value: location.label),
        (
          label: strings.location,
          value: request.location.trim().isEmpty ? '—' : request.location,
        ),
      ],
    );
  }
}
