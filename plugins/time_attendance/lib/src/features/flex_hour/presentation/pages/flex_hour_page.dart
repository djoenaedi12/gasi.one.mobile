import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/requests/presentation/attendance_request_workspace_page.dart';
import '../../../../shared/requests/presentation/attendance_request_card.dart';
import '../../../../shared/requests/presentation/attendance_request_formatters.dart';
import '../../domain/entities/flex_hour.dart';
import '../../domain/entities/flex_hour_draft.dart';
import '../../domain/entities/flex_hour_shift_filter.dart';
import '../../domain/repositories/flex_hour_repository.dart';
import '../widgets/flex_hour_card.dart';
import '../widgets/flex_hour_detail_fields.dart';
import 'flex_hour_form_page.dart';

class FlexHourPage extends StatelessWidget {
  const FlexHourPage({
    super.key,
    required this.repository,
    required this.attachments,
    required this.references,
    required this.contextProvider,
  });

  final FlexHourRepository repository;
  final AttachmentRepository attachments;
  final RequestReferenceRepository references;
  final BusinessContextProvider contextProvider;

  Widget _form(FlexHour? request) => FlexHourFormPage(
    repository: repository,
    attachments: attachments,
    contextProvider: contextProvider,
    request: request,
  );

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return AttendanceRequestWorkspacePage<FlexHour, FlexHourDraft>(
      repository: repository,
      attachments: attachments,
      references: references,
      contextProvider: contextProvider,
      title: strings.flexHour,
      newRequestLabel: strings.newFlexHour,
      searchHint: strings.searchFlexHourRequests,
      additionalFiltersBuilder: (_, query) => [
        RequestFilterDefinition.multiSelectReference(
          title: strings.shift,
          references: references,
          kind: RequestReferenceKind.shift,
          selected: FlexHourShiftFilter.read(query),
          selectionKey: FlexHourShiftFilter.selectionKey,
          filters: const {'showInRequest': null},
        ),
      ],
      cardBuilder: (request) => FlexHourCard(request: request),
      skeletonBuilder: (_) => AttendanceRequestCardSkeleton(
        detail: '${strings.shift} · 00:00 – 00:00',
        detailIcon: Icons.schedule_outlined,
      ),
      formBuilder: _form,
      editTitle: strings.editFlexHour,
      detailFieldsBuilder: (_, request, download) =>
          FlexHourDetailFields(request: request, download: download),
      summaryFields: (_, request) => [
        (
          label: strings.effectivePeriod,
          value: formatAttendanceDateRange(
            request.dateFrom,
            request.dateTo,
            strings,
          ),
        ),
        (
          label: strings.shift,
          value: formatAttendanceReference(request.shift) ?? '—',
        ),
      ],
    );
  }
}
